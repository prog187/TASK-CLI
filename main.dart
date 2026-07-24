

import 'dart:io';
import 'models/normal_task.dart';
import 'models/urgent_task.dart';
import 'models/priority.dart';
import 'models/task.dart';
import 'service/task_service.dart';
import 'repository/json_task_storage.dart';
import 'exception/task_exception.dart';

int? readInt(String prompt) {
  while (true) {
    stdout.write(prompt);
    final input = stdin.readLineSync();
    if (input == null || input.trim().isEmpty) return null;
    final value = int.tryParse(input.trim());
    if (value != null) return value;
    print('Entrée invalide : veuillez saisir un nombre entier.');
  }
}

DateTime? readDate(String prompt) {
  while (true) {
    stdout.write(prompt);
    final input = stdin.readLineSync();
    if (input == null || input.trim().isEmpty) return null;
    try {
      return DateTime.parse(input.trim());
    } catch (_) {
      print('Format invalide : utilisez le format AAAA-MM-JJ (ex: 2026-12-31).');
    }
  }
}

void printList(List<Task> tasks) {
  if (tasks.isEmpty) {
    print('Aucune tâche.');
    return;
  }
  print(' =====Liste des tâches=====');
  for (var i = 0; i < tasks.length; i++) {
    final t = tasks[i];
    print('''
Numero :${i + 1}
Tâche : ${t.title}
Ajoutée le : ${t.createdAt}
Priorité : ${t.priority}
Deadline : ${t.deadline ?? "Aucune"}
Description : ${t.description ?? "Aucune description"}
''');
  }
  print(' =====Fin de la Liste des tâches=====');
}

void main() async {
  
  final storage = JsonTaskStorage(); 
  final service = TaskService(storage);
  await service.init(); 
  var running = true;
  while (running) {
    print('''
========= TASK MANAGER =========
1. Ajouter une tâche
2. Afficher les tâches
3. Terminer une tâche
4. Supprimer une tâche
5. Trier par priorité
6. Trier par date
7. Sauvegarder
8. Quitter
Choix :
''');
    final choix = stdin.readLineSync();
    switch (choix) {
      case '1':
        print('Titre : ');
        final title = stdin.readLineSync() ?? '';
        print('Description: ');
        final description = stdin.readLineSync();
        print('Priorité (low/medium/high) : ');
        final priorityInput = stdin.readLineSync();
        final matches = Priority.values.where((p) => p.name == priorityInput);
        Priority priority;
        if (matches.isEmpty) {
          print('Priorité invalide, "low" appliquée par défaut.');
          priority = Priority.low;
        } else {
          priority = matches.first;
        }

        final Task task;
        if (priorityInput == 'high') {
          final deadline = readDate('Ajouter une date limite au format YYYY-MM-DD : ');
          task = UrgentTask(
            title: title,
            priority: priority,
            createdAt: DateTime.now(),
            description: description,
            deadline: deadline ?? DateTime.now().add(const Duration(days: 1)),
          );
        } else {
          task = NormalTask(
            title: title,
            priority: priority,
            createdAt: DateTime.now(),
            description: description,
          );
        }
        service.add(task);
        print('Tâche ajoutée');
        break;

      case '2':
        printList(service.getAllTasks());
        break;

      case '3':
        final id = readInt('ID de la tâche : ');
        if (id == null) {
          print('Annulé.');
          break;
        }
        try {
          service.markAsCompleted(id);
          print('Tâche terminée');
        } on TaskException catch (e) {
          print(e);
        }
        break;

      case '4':
        final id = readInt('ID de la tâche : ');
        if (id == null) {
          print('Annulé.');
          break;
        }
        try {
          service.delete(id);
          print('Tâche supprimée');
        } on TaskException catch (e) {
          print(e);
        }
        break;

      case '5':
        printList(service.sortByPriority());
        break;

      case '6':
        printList(service.sortByDate());
        break;

      case '7':
        await service.save();
        print('Sauvegarde effectuée');
        break;

      case '8':
        await service.save();
        print('Au revoir');
        running = false;
        break;

      default:
        print('Choix invalide');
    }
  }
}