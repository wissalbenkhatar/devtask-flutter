// Socle (gelé après le tag v0-socle)

import 'package:flutter/material.dart';

import '../models/task.dart';
import '../utils/constants.dart';

class PriorityBadge extends StatelessWidget {
  const PriorityBadge({super.key, required this.priority});

  final TaskPriority priority;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(Icons.flag, size: 14, color: priorityColor(priority)),
      label: Text(priorityLabel(priority)),
      visualDensity: VisualDensity.compact,
    );
  }
}
