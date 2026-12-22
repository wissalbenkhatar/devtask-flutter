// Socle (gelé après le tag v0-socle) : thème, barre du bas, routes nommées.

import 'package:flutter/material.dart';

import 'models/project.dart';
import 'models/task.dart';
import 'screens/dashboard_screen.dart';
import 'screens/project_detail_screen.dart';
import 'screens/project_form_screen.dart';
import 'screens/project_list_screen.dart';
import 'screens/task_form_screen.dart';
import 'utils/constants.dart';
import 'utils/app_theme.dart';

class DevTaskApp extends StatelessWidget {
  const DevTaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DevTask',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      initialRoute: Routes.home,
      onGenerateRoute: _onGenerateRoute,
    );
  }

  static Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.projectDetail:
        {
          final projectId = settings.arguments as String;
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => ProjectDetailScreen(projectId: projectId),
          );
        }
      case Routes.projectForm:
        {
          final project = settings.arguments as Project?;
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => ProjectFormScreen(project: project),
          );
        }
      case Routes.taskForm:
        {
          final args = settings.arguments as TaskFormArgs;
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => TaskFormScreen(args: args),
          );
        }
      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const HomeShell(),
        );
    }
  }
}

/// Barre du bas à 2 onglets : Tableau de bord / Projets.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          DashboardScreen(onSeeAll: () => setState(() => _index = 1)),
          const ProjectListScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Tableau de bord',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            selectedIcon: Icon(Icons.folder),
            label: 'Projets',
          ),
        ],
      ),
    );
  }
}
