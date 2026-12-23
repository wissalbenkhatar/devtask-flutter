// Propriétaire : Diae

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/project.dart';
import '../providers/devtask_provider.dart';
import '../utils/app_colors.dart';
import '../utils/constants.dart';
import '../widgets/project_card.dart';
import '../widgets/stat_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, this.onSeeAll});

  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DevTaskProvider>();
    final total = provider.taskCount;
    final done = provider.doneTaskCount;
    final percent = total == 0 ? 0 : (done * 100 / total).round();
    // Les 2 derniers projets ajoutés : un projet créé apparaît en premier.
    final recent = provider.projects.reversed.take(2).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const _DashboardHero(),
          // Tout le contenu remonte de 27 pixels sur l'en-tête, comme dans Figma.
          Transform.translate(
            offset: const Offset(0, -27),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- 1. Les 3 chiffres clés ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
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
                      const SizedBox(height: 11),
                      // Bandeau des retards et échéances proches
                      _DeadlineBanner(
                        overdue: provider.overdueProjects,
                        dueSoon: provider.dueSoonProjects,
                      ),
                    ],
                  ),
                ),

                // --- 2. Titre « Projets récents » + « Tout voir » ---
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 28, 12, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Projets récents',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.text,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Continuez là où vous vous êtes arrêté·e',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: onSeeAll,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.purpleDark,
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Tout voir',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Icon(Icons.chevron_right, size: 16),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // --- 3. Les 2 projets récents (carte de Wissal) ---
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
                  ProjectCard(
                    project: project,
                    onTap: () => Navigator.pushNamed(
                      context,
                      Routes.projectDetail,
                      arguments: project.id,
                    ),
                  ),

                // --- 4. Bouton « Créer un nouveau projet » ---
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: () =>
                          Navigator.pushNamed(context, Routes.projectForm),
                      icon: const Icon(Icons.add),
                      label: const Text('Créer un nouveau projet'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.purple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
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
                      child: const Icon(
                        Icons.check,
                        size: 18,
                        color: AppColors.purple,
                      ),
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
                      child: const Icon(
                        Icons.person_outline,
                        size: 20,
                        color: AppColors.purple,
                      ),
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

/// Bandeau d'alerte : projets en retard, échéances proches, ou tout va bien.
class _DeadlineBanner extends StatelessWidget {
  const _DeadlineBanner({required this.overdue, required this.dueSoon});

  final List<Project> overdue;
  final List<Project> dueSoon;

  @override
  Widget build(BuildContext context) {
    late final IconData icon;
    late final Color color;
    late final Color background;
    late final String title;
    late final String detail;

    if (overdue.isNotEmpty) {
      icon = Icons.warning_amber_rounded;
      color = AppColors.danger;
      background = AppColors.danger.withValues(alpha: 0.10);
      title = overdue.length == 1
          ? '1 projet en retard'
          : '${overdue.length} projets en retard';
      detail = overdue.map((p) => p.name).join(', ');
    } else if (dueSoon.isNotEmpty) {
      icon = Icons.schedule;
      color = AppColors.orange;
      background = AppColors.orangeSoft;
      title = dueSoon.length == 1
          ? '1 échéance dans les 7 jours'
          : '${dueSoon.length} échéances dans les 7 jours';
      detail = dueSoon.map((p) => p.name).join(', ');
    } else {
      icon = Icons.check_circle_outline;
      color = AppColors.green;
      background = AppColors.greenSoft;
      title = 'Tout est à jour';
      detail = "Aucun projet en retard ni d'échéance proche";
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
