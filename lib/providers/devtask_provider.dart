// Socle + une section par membre.
//
// RÈGLES :
//  - Le cœur (ci-dessous, jusqu'à la première section) est GELÉ après v0-socle.
//  - Chaque membre écrit UNIQUEMENT entre ses marqueurs « ===== Prénom ... ===== »
//    et « ===== fin Prénom ===== ». Ne touche pas aux marqueurs des autres.
//  - Toute méthode qui modifie les données finit par notifyListeners().
//  - Les ids viennent de newId().

import 'package:flutter/foundation.dart';

import '../data/demo_data.dart';
import '../models/member.dart';
import '../models/project.dart';
import '../models/task.dart';

class DevTaskProvider extends ChangeNotifier {
  /// Sans argument : charge les données de démonstration.
  /// Dans les tests, on peut passer ses propres listes (même vides).
  DevTaskProvider({
    List<Member>? members,
    List<Project>? projects,
    List<Task>? tasks,
  }) : _members = List.of(members ?? demoMembers),
       _projects = List.of(projects ?? demoProjects),
       _tasks = List.of(tasks ?? demoTasks);

  final List<Member> _members;
  final List<Project> _projects;
  final List<Task> _tasks;

  List<Member> get members => List.unmodifiable(_members);
  List<Project> get projects => List.unmodifiable(_projects);
  List<Task> get tasks => List.unmodifiable(_tasks);

  // ---------------------------------------------------------------- cœur ---

  int _idSeq = 0;

  /// Nouvel identifiant unique (microsecondes + compteur anti-doublon).
  String newId() => '${DateTime.now().microsecondsSinceEpoch}_${_idSeq++}';

  /// null si le projet n'existe pas.
  Project? projectById(String id) {
    for (final p in _projects) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// null si le membre n'existe pas.
  Member? memberById(String id) {
    for (final m in _members) {
      if (m.id == id) return m;
    }
    return null;
  }

  /// Tâches d'un projet, éventuellement filtrées sur un statut.
  List<Task> tasksOf(String projectId, {TaskStatus? status}) {
    return _tasks
        .where(
          (t) =>
              t.projectId == projectId &&
              (status == null || t.status == status),
        )
        .toList();
  }

  /// Progression d'un projet : tâches terminées / tâches totales (0.0 à 1.0).
  /// 0 si le projet n'a aucune tâche (jamais de division par zéro).
  double progressOf(String projectId) {
    final all = tasksOf(projectId);
    if (all.isEmpty) return 0;
    final done = all.where((t) => t.status == TaskStatus.termine).length;
    return done / all.length;
  }

  // ===== Diae : tableau de bord =====
  int get projectCount => _projects.length;
  int get taskCount => _tasks.length;
  int get doneTaskCount =>
      _tasks.where((t) => t.status == TaskStatus.termine).length;

  /// Une date sans l'heure : on compare des jours, pas des heures.
  DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// En retard : échéance déjà passée ET projet pas terminé.
  bool isOverdue(String projectId) {
    final p = projectById(projectId);
    if (p == null) return false;
    final today = _day(DateTime.now());
    return _day(p.dueDate).isBefore(today) &&
        stateOf(projectId) != ProjectState.termine;
  }

  /// Échéance proche : dans les [days] prochains jours (aujourd'hui compris),
  /// pas encore en retard et pas terminé.
  bool isDueSoon(String projectId, {int days = 7}) {
    final p = projectById(projectId);
    if (p == null) return false;
    final today = _day(DateTime.now());
    final due = _day(p.dueDate);
    return !due.isBefore(today) &&
        !due.isAfter(today.add(Duration(days: days))) &&
        stateOf(projectId) != ProjectState.termine;
  }

  List<Project> get overdueProjects =>
      _projects.where((p) => isOverdue(p.id)).toList();

  List<Project> get dueSoonProjects =>
      _projects.where((p) => isDueSoon(p.id)).toList();
  // ===== fin Diae =====

  // ===== Wissal : liste des projets =====

  /// État d'un projet, déduit de ses tâches.
  ProjectState stateOf(String projectId) {
    final tasks = tasksOf(projectId);

    // Aucune tâche -> pas commencé
    if (tasks.isEmpty) return ProjectState.nonCommence;

    // Au moins une tâche et toutes terminées -> terminé
    if (tasks.every((t) => t.status == TaskStatus.termine)) {
      return ProjectState.termine;
    }

    // Toutes "à faire" -> pas commencé
    if (tasks.every((t) => t.status == TaskStatus.aFaire)) {
      return ProjectState.nonCommence;
    }

    // Tous les autres cas -> en cours
    return ProjectState.enCours;
  }

  /// Recherche par nom + filtre par état. state == null veut dire « Tous ».
  List<Project> filterProjects({String query = '', ProjectState? state}) {
    final q = query.trim().toLowerCase();
    return _projects.where((p) {
      final nameOk = q.isEmpty || p.name.toLowerCase().contains(q);
      final stateOk = state == null || stateOf(p.id) == state;
      return nameOk && stateOk;
    }).toList();
  }

  // ===== fin Wissal =====

  // ===== Marwa : détail du projet =====
  // Change le statut d'une tâche. Ne fait rien si l'id n'existe pas
  void changeStatus(String taskId, TaskStatus status) {
    for (int i = 0; i < _tasks.length; i++) {
      if (_tasks[i].id == taskId) {
        _tasks[i] = _tasks[i].copyWith(status: status);
        notifyListeners();
        return;
      }
    }
  }

  // Supprime une tâche. Ne fait rien si l'id n'existe pas
  void deleteTask(String id) {
    for (int i = 0; i < _tasks.length; i++) {
      if (_tasks[i].id == id) {
        _tasks.removeAt(i);
        notifyListeners();
        return;
      }
    }
  }
  // ===== fin Marwa =====

  // ===== Safae : formulaire de projet =====
  void addProject(Project p) {
    _projects.add(p);
    notifyListeners();
  }

  void updateProject(Project p) {
    final index = _projects.indexWhere((e) => e.id == p.id);
    if (index == -1) return; //rien à modifier : on arrête sans modifier
    _projects[index] = p;
    notifyListeners();
  }

  /// Supprime aussi toutes les tâches du projet.
  void deleteProject(String id) {
    _projects.removeWhere((p) => p.id == id);
    _tasks.removeWhere((t) => t.projectId == id);
    notifyListeners();
  }
  // ===== fin Safae =====

  // ===== Kaoutar : formulaire de tâche =====
  /// Retourne false (sans rien modifier) si le projet n'existe pas.
  bool addTask(Task t) {
    if (projectById(t.projectId) == null) {
      return false;
    }
    _tasks.add(t);
    notifyListeners();
    return true;
  }

  void updateTask(Task t) {
    final index = _tasks.indexWhere((task) => task.id == t.id);
    if (index == -1) return;
    _tasks[index] = t;
    notifyListeners();
  }
  // ===== fin Kaoutar =====
}
