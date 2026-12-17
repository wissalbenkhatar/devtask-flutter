// Propriétaire : Wissal

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/project.dart';
import '../providers/devtask_provider.dart';
import '../utils/app_colors.dart';
import '../utils/constants.dart';
import '../widgets/empty_state.dart';
import '../widgets/project_card.dart';

/// Écran 2 : liste des projets avec recherche par nom et filtre par état.
/// StatefulWidget car il garde le texte saisi et le filtre choisi (état local).
class ProjectListScreen extends StatefulWidget {
  const ProjectListScreen({super.key});

  @override
  State<ProjectListScreen> createState() => _ProjectListScreenState();
}

class _ProjectListScreenState extends State<ProjectListScreen> {
  String _query = '';
  ProjectState? _filter; // null = « Tous »

  // Création : route sans argument
  void _newProject() => Navigator.pushNamed(context, Routes.projectForm);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DevTaskProvider>();
    final total = provider.projects.length;
    final projects = provider.filterProjects(query: _query, state: _filter);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _newProject,
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Nouveau projet'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- En-tête blanc ---
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
                22, MediaQuery.of(context).padding.top + 22, 22, 20),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ESPACE DE TRAVAIL',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.3,
                          color: AppColors.purple,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Mes projets',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                      Text(
                        total > 1
                            ? '$total projets au total'
                            : '$total projet au total',
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: _newProject,
                  borderRadius: BorderRadius.circular(13),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.purple,
                      borderRadius: BorderRadius.circular(13),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x3D8B7CF6),
                          blurRadius: 15,
                          offset: Offset(0, 7),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),

          // --- Recherche ---
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: SizedBox(
              height: 48,
              child: TextField(
                style: const TextStyle(fontSize: 12, color: AppColors.text),
                decoration: InputDecoration(
                  hintText: 'Rechercher un projet...',
                  prefixIcon: const Icon(Icons.search,
                      size: 19, color: AppColors.muted),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.purple),
                  ),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
          ),

          // --- Filtre par état ---
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
            child: Row(
              children: [
                _filterChip('Tous', null),
                for (final s in ProjectState.values)
                  _filterChip(projectStateText(s), s),
              ],
            ),
          ),

          // --- Liste ou message vide ---
          Expanded(
            child: total == 0
                ? const EmptyState(message: 'Aucun projet')
                : projects.isEmpty
                ? const EmptyState(
              message: 'Aucun résultat',
              icon: Icons.search_off,
            )
                : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
              itemCount: projects.length,
              itemBuilder: (context, index) {
                final project = projects[index];
                return ProjectCard(
                  project: project,
                  onTap: () => Navigator.pushNamed(
                    context,
                    Routes.projectDetail,
                    arguments: project.id,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Un ChoiceChip du filtre ; un seul est sélectionné à la fois.
  Widget _filterChip(String label, ProjectState? state) {
    final selected = _filter == state;
    return Padding(
      padding: const EdgeInsets.only(right: 7),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        selectedColor: AppColors.purple,
        backgroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        labelStyle: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : AppColors.muted,
        ),
        shape: StadiumBorder(
          side: BorderSide(
              color: selected ? AppColors.purple : AppColors.border),
        ),
        onSelected: (_) => setState(() => _filter = state),
      ),
    );
  }
}