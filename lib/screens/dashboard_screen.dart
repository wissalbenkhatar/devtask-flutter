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
    final total = provider.taskCount;
    final done = provider.doneTaskCount;
    final percent = total == 0 ? 0 : (done * 100 / total).round();
    final recent = provider.projects.take(2).toList();
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const _DashboardHero(),
          // Les cartes remontent de 27 pixels sur l'en-tête, comme dans Figma.
          Transform.translate(
            offset: const Offset(0, -27),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                      const SizedBox(width: 11),
                      Expanded(
                        child: StatCard(
                          icon: Icons.schedule,
                          label: 'Tâches',
                          value: '$total',
                          color: AppColors.blue,
                          softColor: AppColors.blueSoft,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 11),
                  StatCard(
                    icon: Icons.check,
                    label: 'Tâches terminées',
                    value: '$done',
                    color: AppColors.green,
                    softColor: AppColors.greenSoft,
                    trailing: _CompletionPill(percent: percent),
                  ),

                  // --- Projets récents (version temporaire) ---
                  const SizedBox(height: 28),
                  const Text(
                    'Projets récents',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Continuez là où vous vous êtes arrêté·e',
                    style: TextStyle(fontSize: 11, color: AppColors.muted),
                  ),
                  const SizedBox(height: 14),
                  if (recent.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                        child: Text(
                          'Aucun projet pour le moment.',
                          style: TextStyle(color: AppColors.muted),
                        ),
                      ),
                    ),
                  for (final project in recent)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              project.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.text,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Échéance : ${dateFormat.format(project.dueDate)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.muted,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ProgressBar(value: provider.progressOf(project.id)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// En-tête violet du tableau de bord (logo, avatar, message d'accueil).
class _DashboardHero extends StatelessWidget {
  const _DashboardHero();

  @override
  Widget build(BuildContext context) {
    // Hauteur de la barre d'état du téléphone (heure, batterie).
    final statusBar = MediaQuery.of(context).padding.top;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: AppColors.purple,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Stack(
        children: [
          // Les deux cercles décoratifs de la maquette.
          Positioned(top: -118, right: -55, child: _circle(230)),
          Positioned(bottom: -82, left: -48, child: _circle(145)),
          Padding(
            padding: EdgeInsets.fromLTRB(22, statusBar + 24, 22, 37),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.check,
                          size: 18, color: AppColors.purple),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'DevTask',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.purpleSoft,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.35),
                          width: 3,
                        ),
                      ),
                      child: const Icon(Icons.person_outline,
                          size: 20, color: AppColors.purple),
                    ),
                  ],
                ),
                const SizedBox(height: 34),
                Text(
                  "Bonjour l'équipe,",
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Prêt·e à avancer ?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Voici un aperçu de votre activité',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _circle(double size) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
    ),
  );
}

/// Pastille verte « 67% » de la carte « Tâches terminées ».
class _CompletionPill extends StatelessWidget {
  final int percent;

  const _CompletionPill({required this.percent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.greenSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$percent%',
        style: const TextStyle(
          color: AppColors.green,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}