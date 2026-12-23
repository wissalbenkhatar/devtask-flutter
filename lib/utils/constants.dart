// Socle (gelé après le tag v0-socle)

import 'package:flutter/material.dart';

import '../models/project.dart';
import '../models/task.dart';
import 'app_colors.dart';

/// Noms des routes (déclarées dans lib/app.dart).
class Routes {
  static const home = '/';

  /// arguments : String (id du projet)
  static const projectDetail = '/project-detail';

  /// arguments : Project? (null = création)
  static const projectForm = '/project-form';

  /// arguments : TaskFormArgs
  static const taskForm = '/task-form';
}

String statusLabel(TaskStatus s) => switch (s) {
  TaskStatus.aFaire => 'À faire',
  TaskStatus.enCours => 'En cours',
  TaskStatus.termine => 'Terminé',
};

Color statusColor(TaskStatus s) => switch (s) {
  TaskStatus.aFaire => AppColors.muted,
  TaskStatus.enCours => AppColors.orange,
  TaskStatus.termine => AppColors.green,
};

String priorityLabel(TaskPriority p) => switch (p) {
  TaskPriority.basse => 'Basse',
  TaskPriority.moyenne => 'Moyenne',
  TaskPriority.haute => 'Haute',
};

Color priorityColor(TaskPriority p) => switch (p) {
  TaskPriority.basse => AppColors.green,
  TaskPriority.moyenne => AppColors.orange,
  TaskPriority.haute => AppColors.danger,
};

String projectStateLabel(ProjectState s) => switch (s) {
  ProjectState.nonCommence => 'Non commencé',
  ProjectState.enCours => 'En cours',
  ProjectState.termine => 'Terminé',
};

const String unassignedLabel = 'Non affectée';
