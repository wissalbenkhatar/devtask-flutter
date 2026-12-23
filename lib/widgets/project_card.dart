// Propriétaire : Wissal

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/project.dart';
import '../providers/devtask_provider.dart';
import '../utils/app_colors.dart';
import '../utils/constants.dart';
import 'progress_bar.dart';

import 'package:intl/intl.dart';

/// Libellé d'un état de projet, tel qu'affiché dans le design.
// Même libellé que l'écran de détail (constants.dart).
String projectStateText(ProjectState s) => projectStateLabel(s);

/// Ligne de la liste des projets : nom, description, échéance, état, progression.
class ProjectCard extends StatelessWidget {
  const ProjectCard({super.key, required this.project, required this.onTap});

  final Project project;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // watch : la carte se redessine si les tâches changent
    final provider = context.watch<DevTaskProvider>();
    final state = provider.stateOf(project.id);
    final progress = provider.progressOf(project.id);
    final percent = (progress * 100).round();

    // Couleurs du design selon l'état du projet
    final c = switch (state) {
      ProjectState.nonCommence => (
        icon: const Color(0xFF5295C4),
        iconBg: AppColors.blueSoft,
        badge: const Color(0xFFC17E2F),
        badgeBg: AppColors.orangeSoft,
        bar: const Color(0xFF83BFE9),
        badgeIcon: null as IconData?,
      ),
      ProjectState.enCours => (
        icon: AppColors.purple,
        iconBg: AppColors.purpleSoft,
        badge: const Color(0xFF715FDC),
        badgeBg: AppColors.purpleSoft,
        bar: AppColors.purple,
        badgeIcon: Icons.schedule as IconData?,
      ),
      ProjectState.termine => (
        icon: const Color(0xFF4F9D7F),
        iconBg: AppColors.greenSoft,
        badge: const Color(0xFF4E9D7F),
        badgeBg: AppColors.greenSoft,
        bar: AppColors.green,
        badgeIcon: Icons.check_circle_outline as IconData?,
      ),
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0B2E2756),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(17),
        child: InkWell(
          borderRadius: BorderRadius.circular(17),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- icône + badge d'état ---
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: c.iconBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.folder_outlined, color: c.icon),
                    ),
                    const Spacer(),
                    if (provider.isOverdue(project.id))
                      Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.danger.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Text(
                          'En retard',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.danger,
                          ),
                        ),
                      ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: c.badgeBg,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (c.badgeIcon != null) ...[
                            Icon(c.badgeIcon, size: 11, color: c.badge),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            projectStateText(state),
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: c.badge,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 13),

                // --- nom + description ---
                Text(
                  project.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                if (project.description.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    project.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.55,
                      color: AppColors.muted,
                    ),
                  ),
                ],
                const SizedBox(height: 12),

                // --- échéance ---
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 13,
                      color: AppColors.muted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Échéance : ${DateFormat('d MMMM yyyy', 'fr').format(project.dueDate)}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // --- progression ---
                Row(
                  children: [
                    const Text(
                      'Progression',
                      style: TextStyle(fontSize: 10, color: AppColors.muted),
                    ),
                    const Spacer(),
                    Text(
                      '$percent%',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                ProgressBar(
                  value: progress,
                  showLabel: false,
                  color: c.bar,
                  height: 6,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
