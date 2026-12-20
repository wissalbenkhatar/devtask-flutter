// Propriétaire : Kaoutar

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/devtask_provider.dart';

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, required this.args});

  final TaskFormArgs args;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();

  String? _assigneeId;
  TaskPriority _priority = TaskPriority.moyenne;
  TaskStatus _status = TaskStatus.aFaire;

  bool get isEditing => widget.args.task != null;

  // Fonction pour remplir les champs avant modification
  @override
  void initState() {
    super.initState();
    final task = widget.args.task;
    if (task != null) {
      _titleController.text = task.title;
      _assigneeId = task.assigneeId;
      _priority = task.priority;
      _status = task.status;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _saveTask() {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<DevTaskProvider>();

    final task = Task(
      id: isEditing
          ? widget.args.task!.id
          : provider.newId(),
      projectId: widget.args.projectId,
      title: _titleController.text.trim(),
      assigneeId: _assigneeId,
      priority: _priority,
      status: _status,
    );

    if (isEditing) {
      provider.updateTask(task);
    } else {
      final success = provider.addTask(task);

      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Projet introuvable.'),
          ),
        );
        return;
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isEditing
              ? 'Tâche modifiée avec succès.'
              : 'Tâche ajoutée avec succès.',
        ),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DevTaskProvider>();
    final members = provider.members;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Modifier une tâche' : 'Nouvelle tâche',
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Titre de la tâche',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 10),

              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'Saisir le titre de la tâche',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.task_alt),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez saisir un titre.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 25),
              const Text(
                'Membre responsable',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 10),

              DropdownButtonFormField<String?>(
                value: _assigneeId,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Non affectée'),
                  ),
                  ...members.map(
                        (member) => DropdownMenuItem<String?>(
                      value: member.id,
                      child: Text(member.name),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _assigneeId = value;
                  });
                },
              ),

              const SizedBox(height: 25),
              const Text(
                'Priorité',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 10),

              DropdownButtonFormField<TaskPriority>(
                value: _priority,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.flag),
                ),
                items: TaskPriority.values.map((priority) {
                  return DropdownMenuItem<TaskPriority>(
                    value: priority,
                    child: Text(_priorityLabel(priority)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _priority = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 25),
              const Text(
                'Statut',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 10),

              DropdownButtonFormField<TaskStatus>(
                value: _status,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.sync),
                ),
                items: TaskStatus.values.map((status) {
                  return DropdownMenuItem<TaskStatus>(
                    value: status,
                    child: Text(_statusLabel(status)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _status = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 35),
              ElevatedButton.icon(
                onPressed: _saveTask,
                icon: const Icon(Icons.save),
                label: Text(
                  isEditing
                      ? 'Enregistrer les modifications'
                      : 'Ajouter la tâche',
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),

              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Annuler'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Traduction des priorités
  String _priorityLabel(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.basse:
        return 'Basse';
      case TaskPriority.moyenne:
        return 'Moyenne';
      case TaskPriority.haute:
        return 'Haute';
    }
  }

  // Traduction des statuts
  String _statusLabel(TaskStatus status) {
    switch (status) {
      case TaskStatus.aFaire:
        return 'À faire';
      case TaskStatus.enCours:
        return 'En cours';
      case TaskStatus.termine:
        return 'Terminé';
    }
  }
}
