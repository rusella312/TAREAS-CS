import 'package:smart_task_manager/core/network/network_exceptions.dart';
import 'package:smart_task_manager/features/tasks/data/datasources/tasks_remote_datasource.dart';
import 'package:smart_task_manager/features/tasks/domain/entities/task.dart';
import 'package:smart_task_manager/features/tasks/domain/repositories/tasks_repository.dart';

class TasksRepositoryImpl implements TasksRepository {
  final TasksRemoteDataSource _remoteDataSource;

  TasksRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Task>> getAllTasks() async {
    try {
      final taskModels = await _remoteDataSource.getAllTasks();
      final tasks = taskModels.map((model) => model.toEntity()).toList();
      return tasks;
    } on NetworkException {
      rethrow;
    }
  }

  @override
  Future<Task> createTask(String title, String description) async {
    try {
      final taskModel = await _remoteDataSource.createTask(title, description);
      return taskModel.toEntity();
    } on NetworkException {
      rethrow;
    }
  }

  @override
  Future<Task> getTaskDetails(int taskId) async {
    try {
      final taskModel = await _remoteDataSource.getTaskDetails(taskId);
      return taskModel.toEntity();
    } on NetworkException {
      rethrow;
    }
  }

  @override
  Future<Task> updateTask(Task task) async {
    try {
      final taskModel = await _remoteDataSource.updateTask(task.id!, task.title, task.description);
      // Manually preserve the completed status, as the API doesn't handle it.
      return taskModel.toEntity().copyWith(completed: task.completed);
    } on NetworkException {
      rethrow;
    }
  }

  @override
  Future<void> deleteTask(int taskId) async {
    try {
      await _remoteDataSource.deleteTask(taskId);
    } on NetworkException {
      rethrow;
    }
  }

  @override
  Future<Task> toggleTaskCompletion(int taskId) async {
    try {
      final task = await getTaskDetails(taskId);
      final updatedTask = task.copyWith(completed: !task.completed);
      return await updateTask(updatedTask);
    } on NetworkException {
      rethrow;
    }
  }
}