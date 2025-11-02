import 'package:smart_task_manager/features/tasks/domain/entities/task.dart';

abstract class TasksRepository {
  Future<List<Task>> getAllTasks();
  Future<Task> createTask(String title, String description);
  Future<Task> getTaskDetails(int taskId);
  Future<Task> updateTask(Task task);
  Future<void> deleteTask(int taskId);
  Future<Task> toggleTaskCompletion(int taskId);
}