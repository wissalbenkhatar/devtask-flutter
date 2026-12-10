// Socle (gelé après le tag v0-socle)

import 'package:flutter/material.dart';

/// Barre de progression. [value] va de 0.0 à 1.0 (voir progressOf).
class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.value, this.showLabel = true});

  final double value;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0).toDouble();
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: v, minHeight: 8),
          ),
        ),
        if (showLabel) ...[
          const SizedBox(width: 8),
          Text('${(v * 100).round()} %'),
        ],
      ],
    );
  }
}
