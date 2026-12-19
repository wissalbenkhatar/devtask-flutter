// Propriétaire : Marwa

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../providers/devtask_provider.dart';
import '../utils/app_colors.dart';
import '../widgets/progress_bar.dart';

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
    //lit le provider et relie l'écran à ses changements
    final DevTaskProvider provider = context.watch<DevTaskProvider>();
   //récupérer le projet par son id
    final Project? project = provider.projectById(widget.projectId);
    if (project == null) {
      return _buildProjectNotFoundScreen();
    }
    //récupérer la liste des tâches
    final List<Task> tasks = provider.tasksOf(widget.projectId);
    // récupérer le taux de progression
    final double progress = provider.progressOf(widget.projectId);

    return Scaffold(
      appBar: AppBar(title: const Text('Détails du projet')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          //construit la carte qui contient les infos du projet
          _buildProjectSummaryCard(
            project: project,
            tasks: tasks,
            progress: progress,
          ),
        ],
      ),
    );
  }
}
 Widget _buildProjectSummaryCard({
    required Project project,
    required List<Task> tasks,
    required double progress,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProjectIcon(),
            const SizedBox(height: 16),
            Text(
              project.name,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            //affichage de description
            if (project.description.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  project.description,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: AppColors.muted,
                  ),
                ),
              ),
            const Divider(height: 33, color: AppColors.border),
            _buildDueDateAndTeamRow(project, tasks),
            const Divider(height: 33, color: AppColors.border),
            _buildProgressSection(progress),
          ],
        ),
      ),
    );
  }

  /// Petite icône dossier sur fond violet pâle.
  Widget _buildProjectIcon() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.purpleSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Icon(Icons.folder_outlined, color: AppColors.purple),
    );
  }

  // Ligne ÉCHÉANCE  et ÉQUIPE 
  Widget _buildDueDateAndTeamRow(Project project, List<Task> tasks) {
    final String dueDateText = DateFormat('dd/MM/yyyy').format(project.dueDate);
   //compter le nbr des membres
    final int teamSize = _countTeamMembers(tasks);
    final String teamText =
        teamSize <= 1 ? '$teamSize membre' : '$teamSize membres';
//organiser les infos horizontalement
    return Row(
      children: [
        Expanded(
          child: _buildInfoItem(
            label: 'ÉCHÉANCE',
            icon: Icons.calendar_today_outlined,
            value: dueDateText,
          ),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.only(left: 14),
            decoration: const BoxDecoration(
              border: Border(left: BorderSide(color: AppColors.border)),
            ),
            child: _buildInfoItem(
              label: 'ÉQUIPE',
              icon: Icons.person_outline,
              value: teamText,
            ),
          ),
        ),
      ],
    );
  }

 // construction d'un bloc d'infos
  Widget _buildInfoItem({
    required String label,
    required IconData icon,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            Icon(icon, size: 16, color: AppColors.text),
            const SizedBox(width: 5),
            Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Nombre de membres différents affectés aux tâches du projet (assigneeId:id de membre affecté à une tache)
  int _countTeamMembers(List<Task> tasks) {
    final Set<String> memberIds = {};
    for (final Task task in tasks) {
      final String? assigneeId = task.assigneeId;
      if (assigneeId != null) {
        memberIds.add(assigneeId);
      }
    }
    return memberIds.length;
  }

 //progression globale
  Widget _buildProgressSection(double progress) {
    final int percent = (progress * 100).round();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Progression globale',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
            Text(
              '$percent%',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.purple,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ProgressBar(value: progress, showLabel: false),
      ],
    );
  }

  // Écran affiché si le projet n'existe plus (évite un plantage)
  Widget _buildProjectNotFoundScreen() {
    return Scaffold(
      appBar: AppBar(title: const Text('Détails du projet')),
      body: const Center(child: Text('Projet introuvable')),
    );
  }

