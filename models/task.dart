import 'priority.dart';
import 'normal_task.dart';
import 'urgent_task.dart';
import '../exception/task_exception.dart';
abstract class Task{
 
  String title;
  Priority priority;
  DateTime? deadline;
  String ? description;
  bool completed;
  DateTime createdAt;

 Task({
  required this.title,
  required this.priority,
 
  this.description,
  DateTime? createdAt,
  this.completed=false,
  this.deadline,
  
}):createdAt = createdAt ?? DateTime.now();
      

 
  String get getTitle => title;
  String? get getDescription =>description;
  Priority get taskPriority => priority;
  DateTime? get getDeadline => deadline;
  DateTime get getDateAdd => createdAt;
 
  Map<String, dynamic> toJson();
  void markAsCompleted();

  factory Task.fromJson(Map<String, dynamic> json) {
    switch (json['type']) {
      case 'urgent':
        return UrgentTask.fromJson(json);
      case 'normal':
        return NormalTask.fromJson(json);
      default:
        
    throw TaskException(message: 'Type de tâche inconnu : "${json['type']}"');
    }
  
}
}
