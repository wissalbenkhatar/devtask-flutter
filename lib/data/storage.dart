// Sauvegarde locale des projets et des tâches (shared_preferences).

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/project.dart';
import '../models/task.dart';
import '../providers/devtask_provider.dart';

const _key = 'devtask_data';

/// Construit le provider avec les données sauvegardées (ou les données de
/// démonstration au premier lancement), puis sauvegarde à chaque changement.
Future<DevTaskProvider> loadProvider() async {
  final prefs = await SharedPreferences.getInstance();

  List<Project>? projects;
  List<Task>? tasks;

  final raw = prefs.getString(_key);
  if (raw != null) {
    final data = jsonDecode(raw) as Map<String, dynamic>;
    projects = (data['projects'] as List)
        .map((e) => Project.fromJson(e as Map<String, dynamic>))
        .toList();
    tasks = (data['tasks'] as List)
        .map((e) => Task.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  final provider = DevTaskProvider(projects: projects, tasks: tasks);

  // notifyListeners() est appelé après chaque modification.
  provider.addListener(() {
    prefs.setString(
      _key,
      jsonEncode({
        'projects': provider.projects.map((p) => p.toJson()).toList(),
        'tasks': provider.tasks.map((t) => t.toJson()).toList(),
      }),
    );
  });

  return provider;
}
