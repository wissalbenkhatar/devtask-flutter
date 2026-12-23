// Socle (gelé après le tag v0-socle)
//
// Jeu de données de démonstration (en mémoire) :
//  - 5 membres, 3 projets (dont un sans tâche), 7 tâches
//  - projectCount = 3, taskCount = 7, doneTaskCount = 4
//  - p1 « Site Web »                  : 4 tâches, 1 terminée  -> 25 %  (en cours)
//  - p2 « Application mobile »       : 3 tâches, 3 terminées -> 100 % (terminé)
//  - p3 « Migration base de données » : aucune tâche          -> 0 %   (non commencé)
//    échéance déjà passée : il apparaît « en retard » sur le tableau de bord

import '../models/member.dart';
import '../models/project.dart';
import '../models/task.dart';

final List<Member> demoMembers = [
  const Member(id: 'm1', name: 'Diae'),
  const Member(id: 'm2', name: 'Wissal'),
  const Member(id: 'm3', name: 'Marawa'),
  const Member(id: 'm4', name: 'Safae'),
  const Member(id: 'm5', name: 'Kaoutar'),
];

final List<Project> demoProjects = [
  Project(
    id: 'p1',
    name: 'Site Web',
    description: 'Refonte du site de la filière.',
    dueDate: DateTime(2027, 2, 15),
  ),
  Project(
    id: 'p2',
    name: 'Application mobile',
    description: 'Application Flutter de suivi des tâches.',
    dueDate: DateTime(2027, 1, 20),
  ),
  Project(
    id: 'p3',
    name: 'Migration base de données',
    description: 'Passage de MySQL vers PostgreSQL.',
    dueDate: DateTime(2026, 12, 15),
  ),
];

final List<Task> demoTasks = [
  const Task(
    id: 't1',
    projectId: 'p1',
    title: 'Créer la maquette',
    assigneeId: 'm1',
    priority: TaskPriority.haute,
    status: TaskStatus.termine,
  ),
  const Task(
    id: 't2',
    projectId: 'p1',
    title: 'Développer la page d\'accueil',
    assigneeId: 'm2',
    priority: TaskPriority.haute,
    status: TaskStatus.enCours,
  ),
  const Task(
    id: 't3',
    projectId: 'p1',
    title: 'Rédiger les contenus',
    assigneeId: 'm3',
    priority: TaskPriority.moyenne,
  ),
  const Task(
    id: 't4',
    projectId: 'p1',
    title: 'Tester sur mobile',
    priority: TaskPriority.basse, // non affectée
  ),
  const Task(
    id: 't5',
    projectId: 'p2',
    title: 'Concevoir les modèles',
    assigneeId: 'm1',
    priority: TaskPriority.haute,
    status: TaskStatus.termine,
  ),
  const Task(
    id: 't6',
    projectId: 'p2',
    title: 'Construire les écrans',
    assigneeId: 'm4',
    priority: TaskPriority.moyenne,
    status: TaskStatus.termine,
  ),
  const Task(
    id: 't7',
    projectId: 'p2',
    title: 'Écrire le README',
    assigneeId: 'm2',
    priority: TaskPriority.basse,
    status: TaskStatus.termine,
  ),
];
