# Task Manager CLI

Application en ligne de commande écrite en **Dart pur** (sans Flutter) pour gérer une liste de tâches, avec persistance locale au format JSON.

## Fonctionnalités

- Ajouter une tâche (titre, description optionnelle, priorité `low` / `medium` / `high`, date limite optionnelle pour les tâches urgentes)
- Lister toutes les tâches
- Trier les tâches par priorité ou par date d'ajout
- Marquer une tâche comme terminée
- Supprimer une tâche
- Sauvegarder / charger les tâches depuis un fichier `task.json` local

## Prérequis

- [Dart SDK](https://dart.dev/get-dart) installé (`>= 3.11.0`)

Vérifier l'installation :

```bash
dart --version
```

## Installation

```bash
git clone <url-du-repo>
cd TASK-CLI
dart pub get
```

`dart pub get` installe les dépendances déclarées dans `pubspec.yaml` (notamment le package `test` utilisé pour les tests unitaires).

## Lancer l'application

```bash
dart run main.dart
```

Un menu interactif s'affiche dans le terminal :

```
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
```

Les tâches sont automatiquement sauvegardées dans `task.json` à la racine du projet (option 7, ou automatiquement en quittant avec l'option 8). Ce fichier est créé au premier ajout de tâche s'il n'existe pas encore.

## Lancer les tests

Le projet contient une suite de tests unitaires (`package:test`) dans `test/task_repository_test.dart`.

```bash
dart test
```

Les tests couvrent notamment :
- l'ajout d'une tâche urgente et d'une tâche normale
- la suppression d'une tâche au bon index (indexation base 1), et la levée d'une `TaskException` sur un index invalide
- le marquage d'une tâche comme terminée au bon index, et la levée d'une `TaskException` sur un index invalide
- le tri des tâches par priorité (`high` → `low`) et par date (plus récent → plus ancien)
- la reconstruction du bon type (`NormalTask`/`UrgentTask`) via `Task.fromJson()`
- un aller-retour complet `save()` → `load()` pour vérifier la persistance de bout en bout

Chaque test est indépendant : un `setUp()` recrée un `TaskService` neuf avant chaque test, adossé à un fichier JSON **dédié aux tests** (`test_task.json`), distinct du fichier utilisé par l'application (`source/task.json`). Un `tearDown()` supprime ce fichier de test après chaque exécution.

## Structure du projet

```
.
├── main.dart                    # Point d'entrée, menu CLI interactif
├── models/
│   ├── task.dart                # Classe abstraite Task (+ factory Task.fromJson centralisé)
│   ├── normal_task.dart         # NormalTask extends Task
│   ├── urgent_task.dart         # UrgentTask extends Task (deadline + comportement propre)
│   └── priority.dart            # enum Priority (low / medium / high)
├── interfaces/
│   └── repository.dart          # interface générique Repository<T> (logique métier)
├── repository/
│   ├── storage.dart             # interface générique Storage<T> (persistance uniquement)
│   └── json_task_storage.dart   # JsonTaskStorage implements Storage<Task> (lecture/écriture JSON)
├── service/
│   └── task_service.dart        # TaskService implements Repository<Task> (logique métier)
├── exception/
│   └── task_exception.dart      # Exception personnalisée TaskException
├── source/
│   └── task.json                # généré automatiquement, contient les tâches sauvegardées
├── test/
│   └── task_repository_test.dart
└── pubspec.yaml
```

## Choix techniques

- **Classe abstraite + héritage** : `Task` est abstraite et déclare deux méthodes abstraites, `toJson()` et `markAsCompleted()`. `NormalTask` et `UrgentTask` en héritent, avec des comportements réellement distincts : `UrgentTask` impose une date limite obligatoire, expose un getter `isOverdue`, et signale explicitement un dépassement d'échéance lors de `markAsCompleted()` — un comportement qui n'existe pas sur `NormalTask`. La désérialisation JSON est centralisée dans un factory constructor `Task.fromJson()`, qui redirige vers `NormalTask.fromJson()` ou `UrgentTask.fromJson()` selon le champ `"type"` du JSON.
- **Séparation persistance / logique métier** : la persistance (`JsonTaskStorage implements Storage<Task>`) et la logique métier (`TaskService implements Repository<Task>`) sont portées par **deux classes distinctes**, reliées par composition plutôt que par une classe qui implémenterait les deux interfaces à la fois. `TaskService` reçoit un `Storage<Task>` en paramètre de constructeur (`TaskService(JsonTaskStorage())`) et lui délègue `save()`/`load()`, sans jamais connaître le détail du format de fichier. Ça permet, par exemple, de remplacer `JsonTaskStorage` par une autre implémentation de `Storage<Task>` (base de données, API distante...) sans toucher à `TaskService`.
- **Interfaces génériques** : `Repository<T>` (logique métier — add/delete/tri/consultation) et `Storage<T>` (persistance — save/load) sont chacune paramétrées par type et implémentées avec un type concret explicite (`Repository<Task>`, `Storage<Task>`).
- **Séparation affichage / logique métier** : `TaskService` ne fait aucun affichage console. Les méthodes de tri (`sortByPriority`, `sortByDate`) et de consultation (`getAll`) retournent des données ; c'est `printList()` dans `main.dart` qui se charge de l'affichage.
- **Exceptions personnalisées** : `TaskException` est levée par `TaskService` pour toute opération invalide (suppression ou complétion à un index inexistant), plutôt que de laisser remonter une `RangeError` générique.
- **Saisies utilisateur robustes** : les entrées de `main.dart` (identifiant numérique, date, priorité) passent par des fonctions dédiées (`readInt`, `readDate`) ou une validation explicite, qui redemandent/informent en cas de saisie invalide plutôt que de laisser le programme planter.
- **Persistance JSON lisible** : `JsonTaskStorage` utilise `JsonEncoder.withIndent('  ')` plutôt que `jsonEncode` brut, pour que `task.json` reste lisible et diffable.

## Qualité de code et analyse statique

Le projet inclut un `analysis_options.yaml` basé sur `package:lints/recommended.yaml`, avec `strict-casts` et `strict-inference` activés — ce qui impose des casts explicites sur toute valeur `dynamic` (typiquement issue de `jsonDecode`) avant de l'assigner à un champ typé. Vérifier le projet :

```bash
dart analyze
```

## Exemple de session complète

```
========= TASK MANAGER =========
1. Ajouter une tâche
2. Afficher les tâches
3. Terminer une tâche
4. Supprimer une tâche
5. Trier par priorité
6. Trier par date
7. Sauvegarder
8. Quitter

Choix : 1
Titre : Rendre le rapport de stage
Description: Version finale à envoyer au tuteur
Priorité (low/medium/high) : high
Ajouter une date limite au format YYYY-MM-DD : 2026-08-15
Tâche ajoutée

Choix : 2
 =====Liste des tâches=====
Numero :1
Tâche : Rendre le rapport de stage
Ajoutée le : 2026-07-24 10:03:12.000
Priorité : Priority.high
Deadline : 2026-08-15 00:00:00.000
Description : Version finale à envoyer au tuteur
 =====Fin de la Liste des tâches=====

Choix : 3
ID de la tâche : 1
Tâche terminée

Choix : 8
Au revoir
```

## Intégration continue

Un workflow GitHub Actions (`.github/workflows/dart_ci.yml`) exécute automatiquement `dart analyze --fatal-warnings` et `dart test` à chaque push et pull request sur `main`.

## Gestion des erreurs et cas limites

- **Index invalide** (suppression ou complétion d'une tâche à une position qui n'existe pas) → `TaskService` lève une `TaskException` avec un message explicite ; `main.dart` l'intercepte et l'affiche sans faire planter le programme.
- **Priorité invalide** à la saisie → la priorité `low` est appliquée par défaut, avec un message informant l'utilisateur du choix effectué (pas d'échec silencieux).
- **Saisie non numérique** attendue (identifiant de tâche) → `readInt()` redemande la saisie en boucle plutôt que de planter sur `int.parse`.
- **Date invalide** attendue (format `AAAA-MM-JJ`) → `readDate()` redemande en boucle plutôt que de planter sur `DateTime.parse`.
- **Tâche urgente sans date limite** → impossible à représenter : `UrgentTask` déclare `deadline` comme paramètre non-nullable, l'erreur est donc détectée à la compilation plutôt qu'à l'exécution (voir `models/urgent_task.dart`).
- **Fichier `task.json` absent ou vide** (premier lancement) → `JsonTaskStorage.load()` retourne une liste vide plutôt que de lever une exception.

## Notes

- Le fichier `task.json` est généré localement et ne doit en général pas être versionné : pensez à l'ajouter à votre `.gitignore` si vous ne voulez pas partager vos données de test.
