import 'task.dart';
import 'priority.dart';

class NormalTask extends Task {
  NormalTask({
    required super.title,
    super.priority = Priority.medium,
    super.completed = false,
    super.createdAt,
    super.description,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'normal',
      'title': title,
      'priority': priority.name,
      'createdAt': createdAt.toIso8601String(),
      'completed': completed,
      'description': description,
    };
  }

  factory NormalTask.fromJson(Map<String, dynamic> json) {
    return NormalTask(
      title: json['title'] as String,
      priority: Priority.values.firstWhere(
        (e) => e.name == json['priority'] as String,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      completed: (json['completed'] as bool?) ?? false,
      description: json['description'] as String?,
    );
  }

  @override
  void markAsCompleted() {
    completed = true;
  }
}