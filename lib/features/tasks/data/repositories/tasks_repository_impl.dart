import 'package:smart_task_manager/features/tasks/data/datasources/tasks_remote_datasource.dart';
import 'package:smart_task_manager/features/tasks/data/models/task_model.dart';
import 'package:smart_task_manager/features/tasks/domain/entities/task.dart';
import 'package:smart_task_manager/features/tasks/domain/repositories/tasks_repository.dart';

class TasksRepositoryImpl implements TasksRepository {
  TasksRepositoryImpl(this._remote);
  final TasksRemoteDataSource _remote;

  @override
  Future<List<Task>> getAll({String? search}) async {
    final models = await _remote.getAll(search: search);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<Task> create(Task task) async {
    print('TasksRepositoryImpl: Creating task: ${task.title}');
    final created = await _remote.create(TaskModel.fromEntity(task));
    print('TasksRepositoryImpl: Task created remotely: ${created.title}');
    return created.toEntity();
  }

  @override
  Future<void> delete(int id) => _remote.delete(id);

  @override
  Future<Task> markCompleted(int id, {required bool completed}) async {
    final m = await _remote.patchCompleted(id, completed: completed);
    return m.toEntity();
  }
}
