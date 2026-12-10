// Propriétaire : Marawa

import 'package:flutter/material.dart';

class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Détail du projet')),
      body: const Center(child: Text('TODO Marawa : Détail du projet')),
    );
  }
}
