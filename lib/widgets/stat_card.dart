// Propriétaire : Diae

import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

/// Carte qui affiche un chiffre clé du tableau de bord.
class StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  /// Couleur de l'icône, et fond pâle derrière elle (palette Figma).
  final Color color;
  final Color softColor;

  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.color = AppColors.purple,
    this.softColor = AppColors.purpleSoft,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: softColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: texts.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: texts.bodyMedium?.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}