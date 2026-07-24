import 'dart:io';

import 'package:test/test.dart';

import '../models/task.dart';
import '../models/normal_task.dart';
import '../models/urgent_task.dart';
import '../models/priority.dart';
import '../service/task_service.dart';
import '../repository/json_task_storage.dart';
import '../exception/task_exception.dart';

void main() {
  const testFilePath = 'test_task.json';

  late TaskService service;

  setUp(() {

    service = TaskService(JsonTaskStorage(path: testFilePath));
  });

  tearDown(() async {
    
    final file = File(testFilePath);
    if (await file.exists()) {
      await file.delete();
    }
  });

  test('add() ajoute une tâche urgente et une tâche normale', () {
    service.add(UrgentTask(
      title: 'Rendez-vous',
      createdAt: DateTime.parse('2026-11-12'),
      deadline: DateTime.parse('2026-12-12'),
      description: 'Consultation médecin',
    ));
    service.add(NormalTask(
      title: 'Réviser Dart',
      priority: Priority.low,
      description: 'Certificat Flutter',
    ));

    final tasks = service.getAllTasks();
    expect(tasks.length, 2);
    expect(tasks.first.title, 'Rendez-vous');
    expect(tasks.last.title, 'Réviser Dart');
  });

  test('delete() supprime la bonne tâche (index base 1)', () {
    service.add(NormalTask(title: 'A', description: 'desc'));
    service.add(NormalTask(title: 'B', description: 'desc'));
    service.add(NormalTask(title: 'C', description: 'desc'));

    service.delete(2);

    final tasks = service.getAllTasks();
    expect(tasks.length, 2);
    expect(tasks.map((t) => t.title), ['A', 'C']);
  });

  test('delete() avec un index invalide lève une TaskException', () {
    service.add(NormalTask(title: 'Seule tâche', description: 'desc'));

    expect(() => service.delete(9), throwsA(isA<TaskException>()));
  });

  test('markAsCompleted() marque la bonne tâche comme terminée', () {
    service.add(NormalTask(title: 'A', description: 'desc'));
    service.add(NormalTask(title: 'B', description: 'desc'));

    service.markAsCompleted(2); 

    final tasks = service.getAllTasks();
    expect(tasks[0].completed, false);
    expect(tasks[1].completed, true);
  });

  test('markAsCompleted() avec un index invalide lève une TaskException', () {
    service.add(NormalTask(title: 'Seule tâche', description: 'desc'));

    expect(() => service.markAsCompleted(9), throwsA(isA<TaskException>()));
  });

  test('sortByPriority() trie les tâches de high à low', () {
    service.add(NormalTask(title: 'Basse', priority: Priority.low));
    service.add(NormalTask(title: 'Haute', priority: Priority.high));
    service.add(NormalTask(title: 'Moyenne', priority: Priority.medium));

    final sorted = service.sortByPriority();

    expect(
      sorted.map((t) => t.priority),
      [Priority.high, Priority.medium, Priority.low],
    );
    
    expect(
      service.getAllTasks().map((t) => t.priority),
      [Priority.high, Priority.medium, Priority.low],
    );
  });

  test('sortByDate() trie les tâches du plus récent au moins récent', () {
    service.add(NormalTask(
      title: 'Ancienne',
      createdAt: DateTime(2026, 1, 1),
    ));
    service.add(NormalTask(
      title: 'Récente',
      createdAt: DateTime(2026, 6, 1),
    ));

    final sorted = service.sortByDate();

    expect(sorted.first.title, 'Récente');
    expect(sorted.last.title, 'Ancienne');
  });

  test('Task.fromJson() reconstruit le bon type selon le champ "type"', () {
    final urgentJson = {
      'type': 'urgent',
      'title': 'Livrer le rapport',
      'priority': 'high',
      'createdAt': DateTime(2026, 7, 1).toIso8601String(),
      'deadline': DateTime(2026, 7, 30).toIso8601String(),
      'completed': false,
      'description': 'Rapport de stage',
    };
    final normalJson = {
      'type': 'normal',
      'title': 'Lire un livre',
      'priority': 'low',
      'createdAt': DateTime(2026, 7, 1).toIso8601String(),
      'completed': false,
      'description': null,
    };

    expect(Task.fromJson(urgentJson), isA<UrgentTask>());
    expect(Task.fromJson(normalJson), isA<NormalTask>());
  });

  test('save() puis load() restituent les mêmes tâches (round-trip JSON)', () async {
    service.add(NormalTask(title: 'Persistée', priority: Priority.medium));
    await service.save();

    final reloaded = TaskService(JsonTaskStorage(path: testFilePath));
    await reloaded.init();

    final tasks = reloaded.getAllTasks();
    expect(tasks.length, 1);
    expect(tasks.first.title, 'Persistée');
  });
}
