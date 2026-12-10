// Propriétaire : Kaoutar

import 'package:flutter/material.dart';

import '../models/task.dart';

class TaskFormScreen extends StatelessWidget {
  const TaskFormScreen({super.key, required this.args});

  final TaskFormArgs args;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Formulaire de tâche')),
      body: const Center(child: Text('TODO Kaoutar : Formulaire de tâche')),
    );
  }
}
