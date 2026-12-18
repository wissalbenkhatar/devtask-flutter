// Propriétaire : Wissal

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/project.dart';
import '../providers/devtask_provider.dart';
import '../utils/constants.dart';
import 'progress_bar.dart';

/// Ligne de la liste des projets : nom, échéance, état, progression.
class ProjectCard extends StatelessWidget {
  const ProjectCard({super.key, required this.project, required this.onTap});

  final Project project;
  final VoidCallback onTap;

  /// Couleur associée à l'état d'un projet.
  Color _stateColor(ProjectState s) => switch (s) {
    ProjectState.nonCommence => Colors.grey,
    ProjectState.enCours => Colors.orange,
    ProjectState.termine => Colors.green,
  };

  @override
  Widget build(BuildContext context) {
    // watch : la carte se redessine si les tâches changent
    final provider = context.watch<DevTaskProvider>();
    final state = provider.stateOf(project.id);
    final progress = provider.progressOf(project.id);
    final due = DateFormat('dd/MM/yyyy').format(project.dueDate);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      project.name,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Chip(
                    avatar: Icon(Icons.circle, size: 12, color: _stateColor(state)),
                    label: Text(projectStateLabel(state)),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.event, size: 16, color: Colors.grey),
                  const SizedBox(width: 6),
                  Text('Échéance : $due'),
                ],
              ),
              const SizedBox(height: 12),
              ProgressBar(value: progress),
            ],
          ),
        ),
      ),
    );
  }
}