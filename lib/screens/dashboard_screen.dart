// Propriétaire : Diae

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/devtask_provider.dart';
import '../widgets/stat_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DevTaskProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Tableau de bord')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}