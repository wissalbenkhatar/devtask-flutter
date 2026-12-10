// Propriétaire : Diae

import 'package:flutter/material.dart';

/// Carte « chiffre » réutilisable (titre, valeur, icône).
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [Icon(icon), Text(value), Text(title)],
        ),
      ),
    );
  }
}
