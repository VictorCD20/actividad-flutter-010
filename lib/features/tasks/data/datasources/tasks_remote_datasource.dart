import 'package:smart_task_manager/core/network/dio_client.dart';
import 'package:smart_task_manager/features/tasks/data/models/task_model.dart';

class TasksRemoteDataSource {
  TasksRemoteDataSource(this._dioClient);
  final DioClient _dioClient;

  Future<List<TaskModel>> getAll({String? search}) async {
    final response = await _dioClient.get<List<dynamic>>('/posts');
    final data = response.data ?? [];
    return data
        .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<TaskModel> create(TaskModel task) async {
    print('TasksRemoteDataSource: Sending task to API: ${task.title}');
    final response = await _dioClient.post<Map<String, dynamic>>(
      '/posts',
      data: task.toJson(),
    );
    print('TasksRemoteDataSource: API response: ${response.data}');
    return TaskModel.fromJson(response.data!);
  }

  Future<void> delete(int id) async {
    await _dioClient.delete<void>('/posts/$id');
  }

  Future<TaskModel> patchCompleted(int id, {required bool completed}) async {
    final response = await _dioClient.patch<Map<String, dynamic>>(
      '/posts/$id',
      data: {'completed': completed},
    );
    return TaskModel.fromJson(response.data!);
  }
}
