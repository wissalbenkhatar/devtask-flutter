import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/devtask_provider.dart';

Future<void> main() async {
  // Nécessaire avant tout code asynchrone dans main()
  WidgetsFlutterBinding.ensureInitialized();
  // Charge les noms de mois et de jours en français pour intl
  await initializeDateFormatting('fr');

  runApp(
    ChangeNotifierProvider(
      create: (_) => DevTaskProvider(),
      child: const DevTaskApp(),
    ),
  );
}
