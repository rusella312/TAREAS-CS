import 'package:smart_task_manager/core/network/dio_client.dart';
import 'package:smart_task_manager/features/tasks/data/models/task_model.dart';

abstract class TasksRemoteDataSource {
  Future<List<TaskModel>> getAllTasks();
  Future<TaskModel> createTask(String title, String description);
  Future<TaskModel> getTaskDetails(int taskId);
  Future<TaskModel> updateTask(int id, String title, String description);
  Future<void> deleteTask(int taskId);
}

class TasksRemoteDataSourceImpl implements TasksRemoteDataSource {
  final DioClient _dioClient;

  TasksRemoteDataSourceImpl(this._dioClient);

  @override
  Future<List<TaskModel>> getAllTasks() async {
    try {
      final response = await _dioClient.get('/posts');
      final tasks = (response.data as List)
          .map((task) => TaskModel.fromJson(task))
          .toList();
      return tasks;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<TaskModel> createTask(String title, String description) async {
    try {
      final response = await _dioClient.post(
        '/posts',
        data: {
          'title': title,
          'body': description,
          'userId': 1, // Placeholder userId
        },
      );
      return TaskModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<TaskModel> getTaskDetails(int taskId) async {
    try {
      final response = await _dioClient.get('/posts/$taskId');
      return TaskModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<TaskModel> updateTask(int id, String title, String description) async {
    try {
      final response = await _dioClient.put(
        '/posts/$id',
        data: {
          'id': id,
          'title': title,
          'body': description,
          'userId': 1,
        },
      );
      return TaskModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> deleteTask(int taskId) async {
    try {
      await _dioClient.delete('/posts/$taskId');
    } catch (e) {
      rethrow;
    }
  }
}