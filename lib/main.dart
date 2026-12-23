import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/storage.dart';

Future<void> main() async {
  // Nécessaire avant tout code asynchrone dans main()
  WidgetsFlutterBinding.ensureInitialized();
  // Charge les noms de mois et de jours en français pour intl
  await initializeDateFormatting('fr');

  // Recharge les projets et les tâches enregistrés
  final provider = await loadProvider();

  runApp(
    ChangeNotifierProvider(
      create: (_) => provider,
      child: const DevTaskApp(),
    ),
  );
}
