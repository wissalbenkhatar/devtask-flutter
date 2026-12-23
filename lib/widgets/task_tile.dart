// Propriétaire : Marwa

import 'package:flutter/material.dart';

import '../models/member.dart';
import '../models/task.dart';
import '../utils/app_colors.dart';
import '../utils/constants.dart';
import 'priority_badge.dart';
import 'status_chip.dart';

/// Ligne d'une tâche : case à cocher, titre, responsable,
/// priorité et statut (modifiable par un menu).
class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.assignee,
    required this.onStatusChanged,
    required this.onTap,
    required this.onDelete,
  });

  final Task task;

  /// Membre responsable ; null = « Non affectée ».
  final Member? assignee;

  /// Appelée quand l'utilisateur choisit un nouveau statut.
  final ValueChanged<TaskStatus> onStatusChanged;

  /// Appelée au clic sur la ligne (ouvrir le formulaire de la tâche).
  final VoidCallback onTap;

  /// Appelée à l'appui long sur la ligne (supprimer la tâche).
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: _buildDoneCheckbox(),
        title: Text(
          task.title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAssigneeRow(),
              const SizedBox(height: 8),
              _buildBadges(),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
        onTap: onTap,
        onLongPress: onDelete,
      ),
    );
  }

  /// Case à cocher : cochée = terminé, décochée = à faire.
  Widget _buildDoneCheckbox() {
    final bool isDone = task.status == TaskStatus.termine;

    return Checkbox(
      value: isDone,
      onChanged: (bool? isChecked) {
        onStatusChanged(
          isChecked == true ? TaskStatus.termine : TaskStatus.aFaire,
        );
      },
      activeColor: AppColors.green,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    );
  }

  /// Avatar à initiales + nom du responsable.
  Widget _buildAssigneeRow() {
    final String name = assignee?.name ?? unassignedLabel;

    return Row(
      children: [
        CircleAvatar(
          radius: 10,
          backgroundColor: AppColors.purpleSoft,
          child: assignee == null
              ? const Icon(
                  Icons.person_outline,
                  size: 12,
                  color: AppColors.purple,
                )
              : Text(
                  _initialsOf(name),
                  style: const TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    color: AppColors.purple,
                  ),
                ),
        ),
        const SizedBox(width: 6),
        Text(
          name,
          style: const TextStyle(fontSize: 11, color: AppColors.muted),
        ),
      ],
    );
  }

  /// Badge de priorité + badge de statut (qui ouvre un menu au clic).
  Widget _buildBadges() {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        PriorityBadge(priority: task.priority),
        PopupMenuButton<TaskStatus>(
          tooltip: 'Changer le statut',
          padding: EdgeInsets.zero,
          onSelected: onStatusChanged,
          itemBuilder: (context) {
            return TaskStatus.values
                .map(
                  (status) => PopupMenuItem<TaskStatus>(
                    value: status,
                    child: Text(statusLabel(status)),
                  ),
                )
                .toList();
          },
          child: StatusChip(status: task.status),
        ),
      ],
    );
  }

  /// Initiales d'un nom : « Léa Martin » donne LM, « Diae » donne DI.
  String _initialsOf(String name) {
    final List<String> words = name.trim().split(' ');
    if (words.length > 1) {
      return (words[0][0] + words[1][0]).toUpperCase();
    }
    final String word = words[0];
    return word.substring(0, word.length < 2 ? word.length : 2).toUpperCase();
  }
}
