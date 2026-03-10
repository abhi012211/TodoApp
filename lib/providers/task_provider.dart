import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/database_service.dart';

class TaskProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _disposed = false;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get mounted => !_disposed;
  
  List<Task> get completedTasks => _tasks.where((task) => task.isCompleted).toList();
  List<Task> get pendingTasks => _tasks.where((task) => !task.isCompleted).toList();
  int get completedTasksCount => completedTasks.length;
  int get pendingTasksCount => pendingTasks.length;

  Future<void> fetchTasks(String userId) async {
    if (_isLoading) return; // Prevent multiple simultaneous calls
    
    _errorMessage = null;
    
    // Use microtask to avoid setState during build
    Future.microtask(() {
      if (!_disposed) {
        _isLoading = true;
        notifyListeners();
      }
    });

    try {
      final tasks = await _databaseService.fetchTasks(userId);
      _tasks = tasks;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  Future<void> addTask(String userId, Task task) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final newTask = await _databaseService.addTask(userId, task);
      _tasks.insert(0, newTask);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateTask(String userId, Task task) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _databaseService.updateTask(userId, task);
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        _tasks[index] = task;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteTask(String userId, String taskId) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _databaseService.deleteTask(userId, taskId);
      _tasks.removeWhere((task) => task.id == taskId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> toggleTaskCompletion(String userId, Task task) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _databaseService.toggleTaskCompletion(userId, task);
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        _tasks[index] = task.copyWith(
          isCompleted: !task.isCompleted,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Future<List<Task>> searchTasks(String userId, String query) async {
    try {
      return await _databaseService.searchTasks(userId, query);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return [];
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }

  void sortTasksByDate() {
    _tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
  }

  void sortTasksByTitle() {
    _tasks.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    notifyListeners();
  }

  void filterTasks(String filter) {
    switch (filter.toLowerCase()) {
      case 'all':
        // All tasks are already in _tasks
        break;
      case 'completed':
        _tasks = _tasks.where((task) => task.isCompleted).toList();
        break;
      case 'pending':
        _tasks = _tasks.where((task) => !task.isCompleted).toList();
        break;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
