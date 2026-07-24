import 'task.dart';
import 'priority.dart';

class UrgentTask extends Task {
  UrgentTask({
    required super.title,
    super.priority = Priority.high,
    super.createdAt,
    required DateTime super.deadline,
    super.completed = false,
    super.description,
  });
  bool get isOverdue => !completed && DateTime.now().isAfter(deadline!);

  @override
  void markAsCompleted() {
    completed = true;
    if (DateTime.now().isAfter(deadline!)) {
      print(
        '⚠ "$title" terminée en retard (échéance : ${deadline!.toIso8601String()}).',
      );
    }
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'urgent',
      'title': title,
      'priority': priority.name,
      'createdAt': createdAt.toIso8601String(),
      'deadline': deadline!.toIso8601String(),
      'completed': completed,
      'description': description,
    };
  }

  factory UrgentTask.fromJson(Map<String, dynamic> json) {
    return UrgentTask(
      title: json['title'] as String,
      priority: Priority.values.firstWhere(
        (e) => e.name == json['priority'] as String,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      deadline: DateTime.parse(json['deadline'] as String),
      completed: (json['completed'] as bool?) ?? false,
      description: json['description'] as String?,
    );
  }
}