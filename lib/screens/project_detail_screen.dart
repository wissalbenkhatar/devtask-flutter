// Propriétaire : Marwa

import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../models/project.dart';

import '../providers/devtask_provider.dart';




/// Écran 3 : détail d'un projet (route '/project-detail').
class ProjectDetailScreen extends StatefulWidget {
  const ProjectDetailScreen({super.key, required this.projectId});
 final String projectId;
  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
 @override
  Widget build(BuildContext context) {
    // On écoute le provider : l'écran se reconstruit à chaque notifyListeners().
    final DevTaskProvider provider = context.watch<DevTaskProvider>();

    // On cherche le projet (null s'il n'existe plus).
    final Project? project = provider.projectById(widget.projectId);
    if (project == null) {
      return _buildProjectNotFoundScreen();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails du projet'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(project.name),
        ],
      ),
    );
  }

  /// Écran affiché si le projet n'existe plus (évite un plantage).
  Widget _buildProjectNotFoundScreen() {
    return Scaffold(
      appBar: AppBar(title: const Text('Détails du projet')),
      body: const Center(child: Text('Projet introuvable')),
    );
  }
}
