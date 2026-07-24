import '../interfaces/repository.dart';
import '../models/task.dart';
import '../repository/storage.dart';
import '../exception/task_exception.dart';

class TaskService implements Repository<Task> {
  final Storage<Task> _storage;
  final List<Task> _tasks = [];

  TaskService(this._storage);

  
  Future<void> init() async {
    final loaded = await _storage.load();
    _tasks
      ..clear()
      ..addAll(loaded);
  }

 
  Future<void> save() => _storage.save(_tasks);

  @override
  void add(Task task) {
    _tasks.add(task);
  }
  @override
  void delete(int index) {
    if (index < 1 || index > _tasks.length) {
      throw TaskException(
        message: 'Aucune tâche à la position $index.',
      );
    }
    _tasks.removeAt(index - 1);
  }
  @override
  void markAsCompleted(int index) {
    if (index < 1 || index > _tasks.length) {
      throw TaskException(
        message: 'Aucune tâche à la position $index.',
      );
    }
    _tasks[index - 1].markAsCompleted();
  }

  @override
  List<Task> getAllTasks() => List.unmodifiable(_tasks);

  @override
  List<Task> sortByPriority() {
    _tasks.sort((a, b) => b.priority.index.compareTo(a.priority.index));
    return getAllTasks();
  }

  @override
  List<Task> sortByDate() {
    _tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return getAllTasks();
  }
}
