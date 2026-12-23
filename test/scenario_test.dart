// Propriétaire : Diae
// Scénario complet du sujet, de bout en bout, à travers le provider :
// créer un projet → ajouter 2 tâches affectées → en terminer une
// → progression de 50 % → filtrer les tâches restantes. Puis les cas limites.

import 'package:devtask/models/project.dart';
import 'package:devtask/models/task.dart';
import 'package:devtask/providers/devtask_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('scénario complet du sujet', () {
    // Aucun projet ni tâche au départ ; les membres de démo restent disponibles.
    final p = DevTaskProvider(projects: [], tasks: []);

    // 1. Créer un projet avec une échéance
    final projectId = p.newId();
    p.addProject(
      Project(
        id: projectId,
        name: 'Projet démo',
        dueDate: DateTime(2027, 6, 30),
      ),
    );
    expect(p.projectById(projectId), isNotNull);
    expect(p.progressOf(projectId), 0.0); // aucune tâche : 0 %

    // 2. Ajouter deux tâches et les affecter à des membres
    final t1 = Task(
      id: p.newId(),
      projectId: projectId,
      title: 'Maquette',
      assigneeId: 'm1',
      priority: TaskPriority.haute,
    );
    final t2 = Task(
      id: p.newId(),
      projectId: projectId,
      title: 'Développement',
      assigneeId: 'm2',
    );
    expect(p.addTask(t1), isTrue);
    expect(p.addTask(t2), isTrue);
    expect(p.tasksOf(projectId).length, 2);
    expect(p.tasksOf(projectId).every((t) => t.assigneeId != null), isTrue);

    // 3. Passer une tâche à « terminé »
    p.changeStatus(t1.id, TaskStatus.termine);

    // 4. Consulter la progression et filtrer les tâches restantes
    expect(p.progressOf(projectId), 0.5); // 2 tâches dont 1 terminée = 50 %
    expect(p.stateOf(projectId), ProjectState.enCours);
    final restantes = p
        .tasksOf(projectId)
        .where((t) => t.status != TaskStatus.termine)
        .toList();
    expect(restantes.map((t) => t.id), [t2.id]);
    expect(p.doneTaskCount, 1); // le tableau de bord suit
  });

  test('cas limites du scénario', () {
    final p = DevTaskProvider(projects: [], tasks: []);
    final projectId = p.newId();
    p.addProject(Project(id: projectId, name: 'P', dueDate: DateTime(2027)));
    final t1 = Task(id: p.newId(), projectId: projectId, title: 'A');
    final t2 = Task(
      id: p.newId(),
      projectId: projectId,
      title: 'B',
      status: TaskStatus.termine,
    );
    p.addTask(t1);
    p.addTask(t2);

    // Une tâche doit appartenir à un projet existant
    expect(
      p.addTask(Task(id: p.newId(), projectId: 'inexistant', title: 'X')),
      isFalse,
    );

    // La progression se recalcule après suppression
    expect(p.progressOf(projectId), 0.5);
    p.deleteTask(t1.id);
    expect(p.progressOf(projectId), 1.0);

    // Supprimer le projet supprime aussi ses tâches
    p.deleteProject(projectId);
    expect(p.projectById(projectId), isNull);
    expect(p.tasksOf(projectId), isEmpty);
  });
}
