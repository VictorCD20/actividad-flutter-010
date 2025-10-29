import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_task_manager/core/network/dio_client.dart';
import 'package:smart_task_manager/features/tasks/data/datasources/tasks_remote_datasource.dart';
import 'package:smart_task_manager/features/tasks/data/repositories/tasks_repository_impl.dart';
import 'package:smart_task_manager/features/tasks/domain/entities/task.dart';
import 'package:smart_task_manager/features/tasks/domain/repositories/tasks_repository.dart';

/// DI: repositorio
final tasksRepositoryProvider = Provider<TasksRepository>((ref) {
  return TasksRepositoryImpl(TasksRemoteDataSource(DioClient()));
});

/// Estado: lista + query
class TasksState {
  const TasksState({
    this.items = const <Task>[],
    this.loading = false,
    this.error,
    this.query = '',
  });
  final List<Task> items;
  final bool loading;
  final String? error;
  final String query;

  TasksState copyWith({
    List<Task>? items,
    bool? loading,
    String? error,
    String? query,
  }) => TasksState(
    items: items ?? this.items,
    loading: loading ?? this.loading,
    error: error,
    query: query ?? this.query,
  );

  List<Task> get filtered {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items
        .where(
          (t) =>
              t.title.toLowerCase().contains(q) ||
              t.description.toLowerCase().contains(q),
        )
        .toList();
  }
}

class TasksNotifier extends Notifier<TasksState> {
  @override
  TasksState build() {
    return const TasksState();
  }

  Future<void> load() async {
    state = state.copyWith(loading: true);
    try {
      final all = await ref.read(tasksRepositoryProvider).getAll();
      state = state.copyWith(items: all, loading: false);
    } on Exception catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  void setQuery(String q) {
    state = state.copyWith(query: q);
  }

  Future<void> add(String title, String desc, bool isPublic) async {
    print('Attempting to add task: $title - $desc - Public: $isPublic');
    try {
      final created = await ref
          .read(tasksRepositoryProvider)
          .create(Task(title: title, description: desc, isPublic: isPublic));
      state = state.copyWith(items: [created, ...state.items]);
      print('Task added successfully: ${created.title}');
    } on Exception catch (e) {
      state = state.copyWith(error: e.toString());
      print('Error adding task: $e');
    }
  }

  Future<void> remove(Task t) async {
    final id = t.id ?? -1;
    final prev = state.items;
    state = state.copyWith(items: prev.where((x) => x != t).toList());
    try {
      if (id > 0) await ref.read(tasksRepositoryProvider).delete(id);
    } on Exception {
      // si falla, revertimos
      state = state.copyWith(items: prev);
    }
  }

  Future<void> toggleComplete(Task t) async {
    final idx = state.items.indexOf(t);
    if (idx < 0) return;
    final updatedLocal = t.copyWith(completed: !t.completed);
    final newList = [...state.items]..[idx] = updatedLocal;
    state = state.copyWith(items: newList);
    try {
      final id = t.id ?? -1;
      if (id > 0) {
        await ref
            .read(tasksRepositoryProvider)
            .markCompleted(id, completed: updatedLocal.completed);
      }
    } on Exception {
      // revertir si falla
      final revert = [...state.items]..[idx] = t;
      state = state.copyWith(items: revert);
    }
  }
}

final tasksProvider = NotifierProvider<TasksNotifier, TasksState>(
  TasksNotifier.new,
);
