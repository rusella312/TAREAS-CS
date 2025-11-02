
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_task_manager/core/network/dio_client.dart';
import 'package:smart_task_manager/core/network/network_exceptions.dart';
import 'package:smart_task_manager/features/tasks/data/datasources/tasks_remote_datasource.dart';
import 'package:smart_task_manager/features/tasks/data/repositories/tasks_repository_impl.dart';
import 'package:smart_task_manager/features/tasks/domain/entities/task.dart';
import 'package:smart_task_manager/features/tasks/domain/repositories/tasks_repository.dart';

// 1. Provider for DioClient
final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient();
});

// 2. Provider for TasksRemoteDataSource
final tasksRemoteDataSourceProvider = Provider<TasksRemoteDataSource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return TasksRemoteDataSourceImpl(dioClient);
});

// 3. Provider for TasksRepository
final tasksRepositoryProvider = Provider<TasksRepository>((ref) {
  final remoteDataSource = ref.watch(tasksRemoteDataSourceProvider);
  return TasksRepositoryImpl(remoteDataSource);
});

// 4. The main StateNotifierProvider for the tasks feature
final tasksProvider = StateNotifierProvider<TasksNotifier, AsyncValue<List<Task>>>((ref) {
  final tasksRepository = ref.watch(tasksRepositoryProvider);
  return TasksNotifier(tasksRepository);
});

class TasksNotifier extends StateNotifier<AsyncValue<List<Task>>> {
  final TasksRepository _tasksRepository;
  static const String _storageKey = 'local_created_tasks';
  final List<Task> _localCreatedTasks = [];

  TasksNotifier(this._tasksRepository) : super(const AsyncValue.loading()) {
    _initialize();
  }

  Future<void> _initialize() async {
    await _loadLocalTasks();
    loadTasks();
  }

  Future<void> _loadLocalTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_storageKey);
      
      if (jsonString != null && jsonString.isNotEmpty) {
        final List<dynamic> jsonList = json.decode(jsonString);
        _localCreatedTasks.clear();
        _localCreatedTasks.addAll(
          jsonList.map((json) => Task.fromMap(json as Map<String, dynamic>)).toList(),
        );
      }
    } catch (e) {
      print('⚠️ Error loading local tasks: $e');
    }
  }

  Future<void> _saveLocalTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = json.encode(
        _localCreatedTasks.map((task) => task.toMap()).toList(),
      );
      await prefs.setString(_storageKey, jsonString);
    } catch (e) {
      print('⚠️ Error saving local tasks: $e');
    }
  }

  Future<void> loadTasks() async {
    state = const AsyncValue.loading();
    try {
      final serverTasks = await _tasksRepository.getAllTasks();
      
      // Filter out server tasks that have been edited locally (same ID exists in local)
      final serverTaskIds = serverTasks.map((t) => t.id).toSet();
      final editedLocalTasks = _localCreatedTasks.where((t) => t.id != null && t.id! <= 100 && serverTaskIds.contains(t.id)).toList();
      final newLocalTasks = _localCreatedTasks.where((t) => t.id == null || t.id! > 100).toList();
      
      // Filter server tasks: remove those that have local edited versions
      final filteredServerTasks = serverTasks.where((serverTask) {
        return !editedLocalTasks.any((localTask) => localTask.id == serverTask.id);
      }).toList();
      
      // Combine: edited local tasks (to preserve edits), new local tasks, and remaining server tasks
      final allTasks = [...editedLocalTasks, ...newLocalTasks, ...filteredServerTasks];
      state = AsyncValue.data(allTasks);
    } on NetworkException catch (e, st) {
      // Even if server fails, show local tasks
      if (_localCreatedTasks.isNotEmpty) {
        state = AsyncValue.data(_localCreatedTasks);
      } else {
        state = AsyncValue.error(e, st);
      }
    }
  }

  Future<void> createTask(String title, String description) async {
    try {
      // Try to create task on server, but always save locally since JSONPlaceholder doesn't persist
      Task newTask;
      try {
        newTask = await _tasksRepository.createTask(title, description);
        // JSONPlaceholder returns IDs > 100 for new tasks, but doesn't persist them
        // So we always save new tasks locally
        if (newTask.id != null && newTask.id! > 100) {
          _localCreatedTasks.insert(0, newTask);
          await _saveLocalTasks();
        }
      } on NetworkException {
        // If server fails, create task locally with ID > 100
        final existingIds = _localCreatedTasks.where((t) => t.id != null).map((t) => t.id!).toList();
        final nextId = existingIds.isEmpty 
            ? 101 
            : (existingIds.reduce((a, b) => a > b ? a : b) + 1);
        newTask = Task(
          id: nextId > 100 ? nextId : 101,
          title: title,
          description: description,
          completed: false,
        );
        _localCreatedTasks.insert(0, newTask);
        await _saveLocalTasks();
      }

      state.whenData((tasks) {
        state = AsyncValue.data([newTask, ...tasks]);
      });
    } catch (e) {
      // The error is not propagated to the state to not show a global error
      // The UI will handle the error locally
      rethrow;
    }
  }

  Future<void> updateTask(int id, String title, String description) async {
    final tasks = state.valueOrNull;
    if (tasks == null) return;

    final index = tasks.indexWhere((t) => t.id == id);
    if (index == -1) return; // Task not found

    final originalTask = tasks[index];
    Task updatedTask;

    // If it's a local task (ID > 100), update locally and save
    if (id > 100) {
      updatedTask = originalTask.copyWith(
        title: title,
        description: description,
      );
      // Update in local tasks list
      final localIndex = _localCreatedTasks.indexWhere((t) => t.id == id);
      if (localIndex != -1) {
        _localCreatedTasks[localIndex] = updatedTask;
        await _saveLocalTasks();
      }
    } else {
      // If it's a server task, try to update on server
      // But since JSONPlaceholder doesn't persist, save it locally as well
      try {
        updatedTask = await _tasksRepository.updateTask(originalTask.copyWith(title: title, description: description));
        // Even if server update succeeds, JSONPlaceholder doesn't persist
        // So we save the updated task locally to preserve the changes
        final existingLocalIndex = _localCreatedTasks.indexWhere((t) => t.id == id);
        if (existingLocalIndex != -1) {
          // Update existing local copy
          _localCreatedTasks[existingLocalIndex] = updatedTask;
        } else {
          // Save as new local task to preserve edits
          _localCreatedTasks.add(updatedTask);
        }
        await _saveLocalTasks();
      } on NetworkException {
        // If server update fails, save locally anyway to preserve the edit
        updatedTask = originalTask.copyWith(
          title: title,
          description: description,
        );
        // Save as local task to preserve the edit
        final existingLocalIndex = _localCreatedTasks.indexWhere((t) => t.id == id);
        if (existingLocalIndex != -1) {
          _localCreatedTasks[existingLocalIndex] = updatedTask;
        } else {
          _localCreatedTasks.add(updatedTask);
        }
        await _saveLocalTasks();
      }
    }

    // Update the state
    final newTasks = List<Task>.from(tasks);
    newTasks[index] = updatedTask;
    state = AsyncValue.data(newTasks);
  }

  Future<void> deleteTask(int taskId) async {
    try {
      // If it's a local task (ID > 100), delete from local storage
      if (taskId > 100) {
        _localCreatedTasks.removeWhere((task) => task.id == taskId);
        await _saveLocalTasks();
      } else {
        // If it's a server task, try to delete from server
        try {
          await _tasksRepository.deleteTask(taskId);
        } on NetworkException {
          // If deletion fails, still remove from UI (optimistic update)
          // Error is handled in the UI
        }
      }

      state.whenData((tasks) {
        state = AsyncValue.data(tasks.where((task) => task.id != taskId).toList());
      });
    } catch (e) {
      // Error is handled in the UI
      rethrow;
    }
  }
  
  Future<Task> getTaskDetails(int taskId) async {
    // If it's a local task (ID > 100), get it from local storage
    if (taskId > 100) {
      final localTask = _localCreatedTasks.firstWhere(
        (task) => task.id == taskId,
        orElse: () => throw Exception('Local task not found'),
      );
      return localTask;
    }
    
    // If it's a server task, get it from the repository
    try {
      return await _tasksRepository.getTaskDetails(taskId);
    } on NetworkException {
      rethrow;
    }
  }

  Future<void> toggleTaskCompletion(int taskId) async {
    final tasks = state.valueOrNull;
    if (tasks == null) return;

    final task = tasks.firstWhere((t) => t.id == taskId, orElse: () => throw Exception('Task not found'));
    Task updatedTask;

    // If it's a local task (ID > 100), toggle locally and save
    if (taskId > 100) {
      updatedTask = task.copyWith(completed: !task.completed);
      // Update in local tasks list
      final localIndex = _localCreatedTasks.indexWhere((t) => t.id == taskId);
      if (localIndex != -1) {
        _localCreatedTasks[localIndex] = updatedTask;
        await _saveLocalTasks();
      }
    } else {
      // If it's a server task, call the repository
      try {
        updatedTask = await _tasksRepository.toggleTaskCompletion(taskId);
      } on NetworkException {
        // Error is handled in the UI
        rethrow;
      }
    }

    state.whenData((currentTasks) {
      final newTasks = [
        for (final t in currentTasks)
          if (t.id == taskId) updatedTask else t,
      ];
      state = AsyncValue.data(newTasks);
    });
  }
}
