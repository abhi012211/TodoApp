import 'package:firebase_database/firebase_database.dart';
import '../models/task.dart';

class DatabaseService {
  final FirebaseDatabase _database = FirebaseDatabase.instance;

  // Get reference to tasks for current user
  DatabaseReference _getTasksRef(String userId) {
    return _database.ref().child('users').child(userId).child('tasks');
  }

  // Fetch all tasks for a user using Firebase SDK
  Future<List<Task>> fetchTasks(String userId) async {
    try {
      final snapshot = await _getTasksRef(userId).get();
      
      if (!snapshot.exists) {
        return []; // No tasks yet
      }
      
      final Map<String, dynamic> data = {};
      
      // Handle the snapshot value properly
      final dynamic snapshotValue = snapshot.value;
      if (snapshotValue != null) {
        if (snapshotValue is Map) {
          final Map<dynamic, dynamic> rawData = snapshotValue as Map<dynamic, dynamic>;
          rawData.forEach((key, value) {
            data[key.toString()] = value;
          });
        }
      }
      
      List<Task> tasks = [];
      data.forEach((key, value) {
        if (value != null) {
          tasks.add(Task.fromMap(Map<String, dynamic>.from(value), key));
        }
      });
      
      // Sort tasks by creation date (newest first)
      tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return tasks;
    } catch (e) {
      throw Exception('Error fetching tasks: $e');
    }
  }

  // Add a new task using Firebase SDK
  Future<Task> addTask(String userId, Task task) async {
    try {
      final taskRef = _getTasksRef(userId).push();
      final now = DateTime.now();
      final taskWithId = task.copyWith(
        id: taskRef.key!,
        createdAt: now,
        updatedAt: now,
      );
      
      await taskRef.set(taskWithId.toMap());
      return taskWithId;
    } catch (e) {
      throw Exception('Error adding task: $e');
    }
  }

  // Update an existing task using Firebase SDK
  Future<void> updateTask(String userId, Task task) async {
    try {
      await _getTasksRef(userId).child(task.id).update(task.toMap());
    } catch (e) {
      throw Exception('Error updating task: $e');
    }
  }

  // Delete a task using Firebase SDK
  Future<void> deleteTask(String userId, String taskId) async {
    try {
      await _getTasksRef(userId).child(taskId).remove();
    } catch (e) {
      throw Exception('Error deleting task: $e');
    }
  }

  // Toggle task completion status
  Future<void> toggleTaskCompletion(String userId, Task task) async {
    try {
      final updatedTask = task.copyWith(
        isCompleted: !task.isCompleted,
        updatedAt: DateTime.now(),
      );
      await updateTask(userId, updatedTask);
    } catch (e) {
      throw Exception('Error toggling task completion: $e');
    }
  }

  // Get stream of tasks for real-time updates (using Firebase SDK)
  Stream<List<Task>> getTasksStream(String userId) {
    return _getTasksRef(userId).onValue.map((event) {
      if (!event.snapshot.exists) {
        return [];
      }
      
      final Map<String, dynamic> data = {};
      
      // Handle the event snapshot value properly
      final dynamic snapshotValue = event.snapshot.value;
      if (snapshotValue != null) {
        if (snapshotValue is Map) {
          final Map<dynamic, dynamic> rawData = snapshotValue as Map<dynamic, dynamic>;
          rawData.forEach((key, value) {
            data[key.toString()] = value;
          });
        }
      }
      
      List<Task> tasks = [];
      data.forEach((key, value) {
        if (value != null) {
          tasks.add(Task.fromMap(Map<String, dynamic>.from(value), key));
        }
      });
      
      // Sort tasks by creation date (newest first)
      tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return tasks;
    });
  }

  // Search tasks by title or description
  Future<List<Task>> searchTasks(String userId, String query) async {
    try {
      final tasks = await fetchTasks(userId);
      if (query.isEmpty) return tasks;
      
      return tasks.where((task) =>
        task.title.toLowerCase().contains(query.toLowerCase()) ||
        task.description.toLowerCase().contains(query.toLowerCase())
      ).toList();
    } catch (e) {
      throw Exception('Error searching tasks: $e');
    }
  }

  // Get completed tasks count
  Future<int> getCompletedTasksCount(String userId) async {
    try {
      final tasks = await fetchTasks(userId);
      return tasks.where((task) => task.isCompleted).length;
    } catch (e) {
      throw Exception('Error getting completed tasks count: $e');
    }
  }

  // Get pending tasks count
  Future<int> getPendingTasksCount(String userId) async {
    try {
      final tasks = await fetchTasks(userId);
      return tasks.where((task) => !task.isCompleted).length;
    } catch (e) {
      throw Exception('Error getting pending tasks count: $e');
    }
  }
}
