// Propriétaire : Diae

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/devtask_provider.dart';
import '../utils/app_colors.dart';
import '../widgets/progress_bar.dart';
import '../widgets/stat_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DevTaskProvider>();
    final texts = Theme.of(context).textTheme;
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(title: const Text('Tableau de bord')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- Les 2 chiffres clés ---
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.folder_outlined,
                  label: 'Projets',
                  value: '${provider.projectCount}',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  icon: Icons.check_circle_outline,
                  label: 'Tâches terminées',
                  value: '${provider.doneTaskCount} / ${provider.taskCount}',
                  color: AppColors.green,
                  softColor: AppColors.greenSoft,
                ),
              ),
            ],
          ),

          // --- Les projets et leur progression ---
          const SizedBox(height: 24),
          Text(
            'Progression des projets',
            style: texts.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 8),

          if (provider.projects.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text(
                  'Aucun projet pour le moment.',
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
            ),

          for (final project in provider.projects)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.name,
                      style: texts.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Échéance : ${dateFormat.format(project.dueDate)}',
                      style: texts.bodySmall?.copyWith(color: AppColors.muted),
                    ),
                    const SizedBox(height: 12),
                    ProgressBar(value: provider.progressOf(project.id)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}