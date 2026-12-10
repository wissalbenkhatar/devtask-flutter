// Propriétaire : Safae

import 'package:flutter/material.dart';

import '../models/project.dart';

class ProjectFormScreen extends StatelessWidget {
  const ProjectFormScreen({super.key, this.project});

  /// null = création, sinon modification.
  final Project? project;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Formulaire de projet')),
      body: const Center(child: Text('TODO Safae : Formulaire de projet')),
    );
  }
}
