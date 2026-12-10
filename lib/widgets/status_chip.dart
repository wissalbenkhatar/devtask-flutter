// Socle (gelé après le tag v0-socle)

import 'package:flutter/material.dart';

import '../models/task.dart';
import '../utils/constants.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final TaskStatus status;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(Icons.circle, size: 12, color: statusColor(status)),
      label: Text(statusLabel(status)),
      visualDensity: VisualDensity.compact,
    );
  }
}
