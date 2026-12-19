// Un group() par membre : n'écris QUE dans ton group.

import 'package:devtask/models/task.dart';
import 'package:devtask/providers/devtask_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:devtask/models/project.dart';

void main() {
  // Socle : vérifie le cœur avec les données de démo (ne pas modifier).
  group('Socle', () {
    test('données de démo : 4 membres, 3 projets, 7 tâches', () {
      final p = DevTaskProvider();
      expect(p.members.length, 4);
      expect(p.projects.length, 3);
      expect(p.tasks.length, 7);
    });

    test('progressOf : 25 %, 100 % et 0 % (projet sans tâche)', () {
      final p = DevTaskProvider();
      expect(p.progressOf('p1'), 0.25);
      expect(p.progressOf('p2'), 1.0);
      expect(p.progressOf('p3'), 0.0);
    });

    test('tasksOf avec et sans filtre de statut', () {
      final p = DevTaskProvider();
      expect(p.tasksOf('p1').length, 4);
      expect(p.tasksOf('p1', status: TaskStatus.termine).length, 1);
      expect(p.tasksOf('inconnu'), isEmpty);
    });

    test('projectById / memberById / newId', () {
      final p = DevTaskProvider();
      expect(p.projectById('p1')?.name, 'Site Web');
      expect(p.projectById('inconnu'), isNull);
      expect(p.memberById('m1')?.name, 'Diae');
      expect(p.newId(), isNot(p.newId()));
    });
  });

  // ===== Diae =====
  group('Diae', () {
    // TODO Diae
  });
  // ===== fin Diae =====

  // ===== Wissal =====
  group('Wissal', () {
    test('stateOf : sans tâche, mélange, tout terminé', () {
      final p = DevTaskProvider();
      expect(p.stateOf('p3'), ProjectState.nonCommence); // aucune tâche
      expect(p.stateOf('p1'), ProjectState.enCours);     // mélange
      expect(p.stateOf('p2'), ProjectState.termine);     // tout terminé
    });

    test('stateOf : toutes les tâches à faire = non commencé', () {
      final p = DevTaskProvider(
        projects: [Project(id: 'x', name: 'X', dueDate: DateTime(2027))],
        tasks: const [
          Task(id: 't1', projectId: 'x', title: 'A'),
          Task(id: 't2', projectId: 'x', title: 'B'),
        ],
        members: const [],
      );
      expect(p.stateOf('x'), ProjectState.nonCommence);
    });

    test('recherche : insensible à la casse, inconnue = vide', () {
      final p = DevTaskProvider();
      final r = p.filterProjects(query: 'web');
      expect(r.length, 1);
      expect(r.first.name, 'Site Web');
      expect(p.filterProjects(query: '  WEB  ').length, 1); // espaces ignorés
      expect(p.filterProjects(query: 'zzz'), isEmpty);
    });

    test('filtre par état et state null = tous', () {
      final p = DevTaskProvider();
      expect(p.filterProjects().length, 3);
      expect(p.filterProjects(state: ProjectState.enCours).map((e) => e.id), ['p1']);
      expect(p.filterProjects(state: ProjectState.termine).map((e) => e.id), ['p2']);
      expect(p.filterProjects(state: ProjectState.nonCommence).map((e) => e.id), ['p3']);
    });

    test('recherche et filtre combinés', () {
      final p = DevTaskProvider();
      expect(p.filterProjects(query: 'web', state: ProjectState.enCours).length, 1);
      expect(p.filterProjects(query: 'web', state: ProjectState.termine), isEmpty);
    });
  });
  // ===== fin Wissal =====

  // ===== Marawa =====
  group('Marawa', () {
    //test marwa
    DevTaskProvider createProviderWithTwoTasks() {
      return DevTaskProvider(
        members: [],
        projects: [],
        tasks: [
          const Task(
            id: 'a',
            projectId: 'px',
            title: 'Tâche A',
            status: TaskStatus.termine,
          ),
          const Task(
            id: 'b',
            projectId: 'px',
            title: 'Tâche B',
            status: TaskStatus.enCours,
          ),
        ],
      );
    }

    test('progression : 2 tâches dont 1 terminée = 50 %', () {
      final provider = createProviderWithTwoTasks();
      expect(provider.progressOf('px'), 0.5);
    });

    test('progression : projet sans tâche = 0 % (pas de division par zéro)', () {
      final provider = createProviderWithTwoTasks();
      expect(provider.progressOf('projet-vide'), 0.0);
    });

    test('progression : toutes les tâches terminées = 100 %', () {
      final provider = createProviderWithTwoTasks();
      provider.changeStatus('b', TaskStatus.termine);
      expect(provider.progressOf('px'), 1.0);
    });

    test('changeStatus : la progression est recalculée', () {
      final provider = createProviderWithTwoTasks();
      provider.changeStatus('a', TaskStatus.aFaire);
      expect(provider.progressOf('px'), 0.0);
    });

    test('changeStatus : modifie uniquement la tâche visée', () {
      final provider = createProviderWithTwoTasks();
      provider.changeStatus('b', TaskStatus.termine);
      expect(provider.tasksOf('px', status: TaskStatus.termine).length, 2);
      expect(provider.tasksOf('px', status: TaskStatus.enCours), isEmpty);
      expect(provider.tasks.length, 2);
    });

    test('deleteTask : la progression est recalculée', () {
      final provider = createProviderWithTwoTasks();
      provider.deleteTask('b'); // il reste seulement la tâche terminée
      expect(provider.progressOf('px'), 1.0);
    });

    test('deleteTask : supprimer toutes les tâches ramène à 0 %', () {
      final provider = createProviderWithTwoTasks();
      provider.deleteTask('a');
      provider.deleteTask('b');
      expect(provider.tasksOf('px'), isEmpty);
      expect(provider.progressOf('px'), 0.0);
    });

    test('changeStatus et deleteTask préviennent les écrans', () {
      final provider = createProviderWithTwoTasks();
      var notificationCount = 0;
      provider.addListener(() => notificationCount++);

      provider.changeStatus('b', TaskStatus.termine);
      provider.deleteTask('a');

      expect(notificationCount, 2);
    });

    test('id inconnu : rien ne change et personne n\'est prévenu', () {
      final provider = createProviderWithTwoTasks();
      var notificationCount = 0;
      provider.addListener(() => notificationCount++);

      provider.changeStatus('inconnu', TaskStatus.termine);
      provider.deleteTask('inconnu');

      expect(provider.tasks.length, 2);
      expect(provider.progressOf('px'), 0.5);
      expect(notificationCount, 0);
    });
  });
  // ===== fin Marawa =====

  // ===== Safae =====
  group('Safae', () {
    // TODO Safae
  });
  // ===== fin Safae =====

  // ===== Kaoutar =====
  group('Kaoutar', () {
    // TODO Kaoutar
  });
  // ===== fin Kaoutar =====
}
