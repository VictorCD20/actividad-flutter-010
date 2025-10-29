import 'package:smart_task_manager/features/tasks/domain/entities/task.dart';

abstract class TasksRepository {
  Future<List<Task>> getAll({String? search});
  Future<Task> create(Task task);
  Future<void> delete(int id);
  Future<Task> markCompleted(int id, {required bool completed});
}
