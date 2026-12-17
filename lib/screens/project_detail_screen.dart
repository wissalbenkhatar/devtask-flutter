// Propriétaire : Marwa

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/member.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../providers/devtask_provider.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/progress_bar.dart';
import '../widgets/task_tile.dart';

/// Les deux filtres possibles de la liste des tâches.
enum TaskFilter { all, remaining }

/// Écran 3 : détail d'un projet (route '/project-detail').
class ProjectDetailScreen extends StatefulWidget {
  const ProjectDetailScreen({super.key});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  // Filtre actuellement choisi (par défaut : toutes les tâches).
  TaskFilter _selectedFilter = TaskFilter.all;

  // ... la suite arrive à la partie 3
}
