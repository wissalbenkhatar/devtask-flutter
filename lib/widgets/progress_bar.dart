// Socle (gelé après le tag v0-socle)

import 'package:flutter/material.dart';

/// Barre de progression. [value] va de 0.0 à 1.0 (voir progressOf).
class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.value,
    this.showLabel = true,
    this.color,
    this.height = 8,
  });

  final double value;
  final bool showLabel;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0).toDouble();
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(height),
            child: LinearProgressIndicator(
              value: v,
              minHeight: height,
              color: color,
              backgroundColor: const Color(0xFFEFEFF5),
            ),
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
