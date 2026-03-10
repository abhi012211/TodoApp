class Task {
  final String id;
  final String title;
  final String description;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.createdAt,
    required this.updatedAt,
  });

  // Create a Task from a Map (for Firebase Realtime Database)
  factory Task.fromMap(Map<String, dynamic> map, String id) {
    try {
      return Task(
        id: id,
        title: map['title']?.toString() ?? '',
        description: map['description']?.toString() ?? '',
        isCompleted: map['isCompleted'] ?? false,
        createdAt: _parseDateTime(map['createdAt']),
        updatedAt: _parseDateTime(map['updatedAt']),
      );
    } catch (e) {
      // Return a default task if parsing fails
      return Task(
        id: id,
        title: map['title']?.toString() ?? 'Untitled Task',
        description: map['description']?.toString() ?? '',
        isCompleted: map['isCompleted'] ?? false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }
  }

  // Helper method to parse DateTime safely
  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        // Try parsing as milliseconds if string parse fails
        try {
          final int milliseconds = int.parse(value);
          return DateTime.fromMillisecondsSinceEpoch(milliseconds);
        } catch (e2) {
          return DateTime.now();
        }
      }
    }
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    return DateTime.now();
  }

  // Convert Task to a Map (for Firebase Realtime Database)
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  // Create a copy of Task with updated fields
  Task copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Task(id: $id, title: $title, description: $description, isCompleted: $isCompleted)';
  }
}
