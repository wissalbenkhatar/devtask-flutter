// Propriétaire : Marwa

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../providers/devtask_provider.dart';
import '../utils/app_colors.dart';
import '../widgets/progress_bar.dart';
import '../utils/constants.dart';
import '../widgets/empty_state.dart';
import '../widgets/confirm_dialog.dart';
import '../models/member.dart';
import '../widgets/task_tile.dart';
enum TaskFilter { all, remaining }
/// Écran 3 : détail d'un projet (route '/project-detail').
class ProjectDetailScreen extends StatefulWidget {
  const ProjectDetailScreen({super.key, required this.projectId});
 final String projectId;
  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
   TaskFilter _selectedFilter = TaskFilter.all;
   @override
  Widget build(BuildContext context) {
    //lit le provider et relie l'écran à ses changements
    final DevTaskProvider provider = context.watch<DevTaskProvider>();
   //récupérer le projet par son id
    final Project? project = provider.projectById(widget.projectId);
    if (project == null) {
      return _buildProjectNotFoundScreen();
    }
    //récupérer la liste des tâches
    final List<Task> tasks = provider.tasksOf(widget.projectId);
    // récupérer le taux de progression
    final double progress = provider.progressOf(widget.projectId);
    final List<Task> visibleTasks = _applySelectedFilter(tasks);
        final ProjectState projectState = provider.stateOf(widget.projectId);

    return Scaffold(
      appBar: AppBar(title: const Text('Détails du projet')),
      body: ListView(
        padding: const EdgeInsets.all(20),
                children: [
          _buildProjectSummaryCard(
            project: project,
            tasks: tasks,
            progress: progress,
            state: projectState,
          ),
          const SizedBox(height: 24),
          _buildTasksSectionHeader(tasks),
          const SizedBox(height: 12),
          _buildFilterChips(),
          const SizedBox(height: 12),
                    _buildTaskList(
            provider: provider,
            allTasks: tasks,
            visibleTasks: visibleTasks,
          ),
                  const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _openTaskForm(),
            icon: const Icon(Icons.add),
            label: const Text('Ajouter une tâche'),
          ),
        ],
                  
      ),
      
    );
  }

 Widget _buildProjectSummaryCard({
    required Project project,
    required List<Task> tasks,
    required double progress,
        required ProjectState state,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
                        _buildIconAndStateRow(state),
            const SizedBox(height: 16),
            Text(
              project.name,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            //affichage de description
            if (project.description.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  project.description,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: AppColors.muted,
                  ),
                ),
              ),
            const Divider(height: 33, color: AppColors.border),
            _buildDueDateAndTeamRow(project, tasks),
            const Divider(height: 33, color: AppColors.border),
            _buildProgressSection(progress),
                        const SizedBox(height: 18),
            _buildProjectActionButtons(project),
          ],
        ),
      ),
    );
  }

  /// Petite icône dossier sur fond violet pâle.
  Widget _buildProjectIcon() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.purpleSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Icon(Icons.folder_outlined, color: AppColors.purple),
    );
  }

  // Ligne ÉCHÉANCE  et ÉQUIPE 
  Widget _buildDueDateAndTeamRow(Project project, List<Task> tasks) {
    final String dueDateText = DateFormat('dd/MM/yyyy').format(project.dueDate);
   //compter le nbr des membres
    final int teamSize = _countTeamMembers(tasks);
    final String teamText =
        teamSize <= 1 ? '$teamSize membre' : '$teamSize membres';
//organiser les infos horizontalement
    return Row(
      children: [
        Expanded(
          child: _buildInfoItem(
            label: 'ÉCHÉANCE',
            icon: Icons.calendar_today_outlined,
            value: dueDateText,
          ),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.only(left: 14),
            decoration: const BoxDecoration(
              border: Border(left: BorderSide(color: AppColors.border)),
            ),
            child: _buildInfoItem(
              label: 'ÉQUIPE',
              icon: Icons.person_outline,
              value: teamText,
            ),
          ),
        ),
      ],
    );
  }

 // construction d'un bloc d'infos
  Widget _buildInfoItem({
    required String label,
    required IconData icon,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            Icon(icon, size: 16, color: AppColors.text),
            const SizedBox(width: 5),
            Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Nombre de membres différents affectés aux tâches du projet (assigneeId:id de membre affecté à une tache)
  int _countTeamMembers(List<Task> tasks) {
    final Set<String> memberIds = {};
    for (final Task task in tasks) {
      final String? assigneeId = task.assigneeId;
      if (assigneeId != null) {
        memberIds.add(assigneeId);
      }
    }
    return memberIds.length;
  }

 //progression globale
  Widget _buildProgressSection(double progress) {
    final int percent = (progress * 100).round();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Progression globale',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
            Text(
              '$percent%',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.purple,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ProgressBar(value: progress, showLabel: false),
      ],
    );
  }

  /// Garde seulement les tâches correspondant au filtre choisi.
  List<Task> _applySelectedFilter(List<Task> tasks) {
    if (_selectedFilter == TaskFilter.remaining) {
      return tasks.where((task) => task.status != TaskStatus.termine).toList();
    }
    return tasks;
  }

  /// Change le filtre et redessine l'écran.
  void _selectFilter(TaskFilter filter) {
    setState(() {
      _selectedFilter = filter;
    });
  }

  /// Texte du compteur : « 1 sur 4 terminée ».
  String _taskCounterText(List<Task> tasks) {
    if (tasks.isEmpty) return 'Aucune tâche';

    final int doneCount =
        tasks.where((task) => task.status == TaskStatus.termine).length;
    final String word = doneCount > 1 ? 'terminées' : 'terminée';
    return '$doneCount sur ${tasks.length} $word';
  }

  /// Titre « Tâches du projet », compteur et bouton +.
  Widget _buildTasksSectionHeader(List<Task> tasks) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tâches du projet',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                _taskCounterText(tasks),
                style: const TextStyle(fontSize: 11, color: AppColors.muted),
              ),
            ],
          ),
        ),
        IconButton.filled(
                    onPressed: () => _openTaskForm(),
          icon: const Icon(Icons.add),
          tooltip: 'Ajouter une tâche',
          style: IconButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  /// Les deux filtres : Toutes / Restantes.
  Widget _buildFilterChips() {
    return Row(
      children: [
        _buildFilterChip(label: 'Toutes', filter: TaskFilter.all),
        const SizedBox(width: 8),
        _buildFilterChip(label: 'Restantes', filter: TaskFilter.remaining),
      ],
    );
  }

  /// Un bouton de filtre, violet quand il est sélectionné.
  Widget _buildFilterChip({required String label, required TaskFilter filter}) {
    final bool isSelected = _selectedFilter == filter;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => _selectFilter(filter),
      showCheckmark: false,
      selectedColor: AppColors.purple,
      backgroundColor: Colors.white,
      side: const BorderSide(color: AppColors.border),
      labelStyle: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: isSelected ? Colors.white : AppColors.text,
      ),
    );
  }

  /// Liste des tâches, ou un message si elle est vide.
   /// Liste des tâches, ou un message si elle est vide.
  Widget _buildTaskList({
    required DevTaskProvider provider,
    required List<Task> allTasks,
    required List<Task> visibleTasks,
  }) {
    if (visibleTasks.isEmpty) {
      final String message =
          allTasks.isEmpty ? 'Aucune tâche' : 'Aucune tâche restante';
      return EmptyState(message: message, icon: Icons.checklist_outlined);
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: visibleTasks.length,
      itemBuilder: (context, index) {
        final Task task = visibleTasks[index];

        return TaskTile(
          task: task,
          assignee: _findAssignee(task, provider),
          onStatusChanged: (TaskStatus newStatus) =>
              _changeTaskStatus(task, newStatus),
          onTap: () => _openTaskForm(task: task),
          onDelete: () => _confirmAndDeleteTask(task),
        );
      },
    );
  }

  /// Membre responsable d'une tâche (null si « Non affectée »).
  Member? _findAssignee(Task task, DevTaskProvider provider) {
    final String? assigneeId = task.assigneeId;
    if (assigneeId == null) return null;
    return provider.memberById(assigneeId);
  }

  /// Demande au provider de changer le statut d'une tâche.
  void _changeTaskStatus(Task task, TaskStatus newStatus) {
    context.read<DevTaskProvider>().changeStatus(task.id, newStatus);
  }

    
  
  
    /// Icône dossier à gauche, badge d'état à droite.
  Widget _buildIconAndStateRow(ProjectState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildProjectIcon(),
        _buildStateBadge(state),
      ],
    );
  }

  /// Pastille colorée : Non commencé / En cours / Terminé.
  Widget _buildStateBadge(ProjectState state) {
    final Color color = switch (state) {
      ProjectState.nonCommence => AppColors.orange,
      ProjectState.enCours => AppColors.purple,
      ProjectState.termine => AppColors.green,
    };
    final Color softColor = switch (state) {
      ProjectState.nonCommence => AppColors.orangeSoft,
      ProjectState.enCours => AppColors.purpleSoft,
      ProjectState.termine => AppColors.greenSoft,
    };
    final IconData? icon = switch (state) {
      ProjectState.nonCommence => null,
      ProjectState.enCours => Icons.schedule,
      ProjectState.termine => Icons.check,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: softColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) Icon(icon, size: 12, color: color),
          if (icon != null) const SizedBox(width: 4),
          Text(
            projectStateLabel(state),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  /// Boutons Modifier et Supprimer le projet.
  Widget _buildProjectActionButtons(Project project) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _openProjectForm(project),
            icon: const Icon(Icons.edit_outlined, size: 16),
            label: const Text('Modifier'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.text,
              side: const BorderSide(color: AppColors.border),
              minimumSize: const Size.fromHeight(44),
              textStyle:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _confirmAndDeleteProject,
            icon: const Icon(Icons.delete_outline, size: 16),
            label: const Text('Supprimer'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              backgroundColor: AppColors.danger.withValues(alpha: 0.08),
              side: BorderSide(
                color: AppColors.danger.withValues(alpha: 0.3),
              ),
              minimumSize: const Size.fromHeight(44),
              textStyle:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Ouvre le formulaire de projet en mode modification.
  void _openProjectForm(Project project) {
    Navigator.pushNamed(context, Routes.projectForm, arguments: project);
  }

  /// Ouvre le formulaire de tâche : création (task == null) ou modification.
  void _openTaskForm({Task? task}) {
    Navigator.pushNamed(
      context,
      Routes.taskForm,
      arguments: TaskFormArgs(widget.projectId, task),
    );
  }

  /// Demande confirmation, supprime le projet puis revient en arrière.
  Future<void> _confirmAndDeleteProject() async {
    final bool isConfirmed = await showConfirmDialog(
      context,
      title: 'Supprimer le projet',
      message: 'Ce projet et toutes ses tâches seront supprimés. Continuer ?',
    );

    // Après un await, on vérifie que l'écran existe encore.
    if (!isConfirmed || !mounted) return;

    context.read<DevTaskProvider>().deleteProject(widget.projectId);
    Navigator.pop(context);
  }

  /// Demande confirmation puis supprime la tâche.
  Future<void> _confirmAndDeleteTask(Task task) async {
    final bool isConfirmed = await showConfirmDialog(
      context,
      title: 'Supprimer la tâche',
      message: 'La tâche « ${task.title} » sera supprimée.',
    );

    if (!isConfirmed || !mounted) return;

    context.read<DevTaskProvider>().deleteTask(task.id);
  }
  // Écran affiché si le projet n'existe plus (évite un plantage)
  Widget _buildProjectNotFoundScreen() {
    return Scaffold(
      appBar: AppBar(title: const Text('Détails du projet')),
      body: const Center(child: Text('Projet introuvable')),
    );
  }

}