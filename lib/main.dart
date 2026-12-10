// Socle (gelé après le tag v0-socle)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/devtask_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => DevTaskProvider(),
      child: const DevTaskApp(),
    ),
  );
}
