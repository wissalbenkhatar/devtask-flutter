// Un group() par membre : n'écris QUE dans ton group.

import 'package:devtask/models/project.dart';
import 'package:devtask/models/task.dart';
import 'package:devtask/providers/devtask_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Socle : vérifie le cœur avec les données de démo (ne pas modifier).
  group('Socle', () {
    test('données de démo : 5 membres, 3 projets, 7 tâches', () {
      final p = DevTaskProvider();
      expect(p.members.length, 5);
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
  // ===== Diae : tableau de bord =====
  group('Diae - compteurs du tableau de bord', () {
    test('les compteurs reflètent les données', () {
      final provider = DevTaskProvider(
        projects: [
          Project(id: 'a', name: 'Projet A', dueDate: DateTime(2027, 1, 1)),
          Project(id: 'b', name: 'Projet B', dueDate: DateTime(2027, 1, 1)),
        ],
        tasks: [
          Task(
            id: '1',
            projectId: 'a',
            title: 'T1',
            status: TaskStatus.termine,
          ),
          Task(id: '2', projectId: 'a', title: 'T2'),
          Task(
            id: '3',
            projectId: 'b',
            title: 'T3',
            status: TaskStatus.termine,
          ),
        ],
      );

      expect(provider.projectCount, 2);
      expect(provider.taskCount, 3);
      expect(provider.doneTaskCount, 2);
    });

    test('sans données, tous les compteurs valent 0', () {
      final provider = DevTaskProvider(projects: [], tasks: []);

      expect(provider.projectCount, 0);
      expect(provider.taskCount, 0);
      expect(provider.doneTaskCount, 0);
    });
  });
  group('Diae - retards et échéances', () {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    test('projet non terminé avec échéance passée : en retard', () {
      final p = DevTaskProvider(
        projects: [
          Project(
            id: 'a',
            name: 'A',
            dueDate: today.subtract(const Duration(days: 3)),
          ),
        ],
        tasks: [const Task(id: '1', projectId: 'a', title: 'T1')],
      );
      expect(p.isOverdue('a'), isTrue);
      expect(p.overdueProjects.length, 1);
    });

    test('projet terminé avec échéance passée : pas en retard', () {
      final p = DevTaskProvider(
        projects: [
          Project(
            id: 'a',
            name: 'A',
            dueDate: today.subtract(const Duration(days: 3)),
          ),
        ],
        tasks: [
          const Task(
            id: '1',
            projectId: 'a',
            title: 'T1',
            status: TaskStatus.termine,
          ),
        ],
      );
      expect(p.isOverdue('a'), isFalse);
      expect(p.overdueProjects, isEmpty);
    });

    test("échéance aujourd'hui : pas encore en retard, mais proche", () {
      final p = DevTaskProvider(
        projects: [Project(id: 'a', name: 'A', dueDate: today)],
        tasks: [],
      );
      expect(p.isOverdue('a'), isFalse);
      expect(p.isDueSoon('a'), isTrue);
    });

    test('échéance dans 3 jours : proche', () {
      final p = DevTaskProvider(
        projects: [
          Project(
            id: 'a',
            name: 'A',
            dueDate: today.add(const Duration(days: 3)),
          ),
        ],
        tasks: [],
      );
      expect(p.dueSoonProjects.length, 1);
    });

    test('échéance dans 30 jours : ni en retard ni proche', () {
      final p = DevTaskProvider(
        projects: [
          Project(
            id: 'a',
            name: 'A',
            dueDate: today.add(const Duration(days: 30)),
          ),
        ],
        tasks: [],
      );
      expect(p.overdueProjects, isEmpty);
      expect(p.dueSoonProjects, isEmpty);
    });
  });
  // ===== fin Diae =====

  // ===== Wissal =====
  group('Wissal', () {
    test('stateOf : sans tâche, mélange, tout terminé', () {
      final p = DevTaskProvider();
      expect(p.stateOf('p3'), ProjectState.nonCommence); // aucune tâche
      expect(p.stateOf('p1'), ProjectState.enCours); // mélange
      expect(p.stateOf('p2'), ProjectState.termine); // tout terminé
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
      expect(p.filterProjects(state: ProjectState.enCours).map((e) => e.id), [
        'p1',
      ]);
      expect(p.filterProjects(state: ProjectState.termine).map((e) => e.id), [
        'p2',
      ]);
      expect(
        p.filterProjects(state: ProjectState.nonCommence).map((e) => e.id),
        ['p3'],
      );
    });

    test('recherche et filtre combinés', () {
      final p = DevTaskProvider();
      expect(
        p.filterProjects(query: 'web', state: ProjectState.enCours).length,
        1,
      );
      expect(
        p.filterProjects(query: 'web', state: ProjectState.termine),
        isEmpty,
      );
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

    test(
      'progression : projet sans tâche = 0 % (pas de division par zéro)',
      () {
        final provider = createProviderWithTwoTasks();
        expect(provider.progressOf('projet-vide'), 0.0);
      },
    );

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
    final nouveau = Project(
      id: 'x',
      name: 'Test',
      dueDate: DateTime(2027, 1, 1),
    );

    test('addProject ajoute le projet', () {
      final p = DevTaskProvider();
      p.addProject(nouveau);
      expect(p.projects.length, 4); // 3 projets de démo + 1
      expect(p.projectById('x')?.name, 'Test');
    });

    test('updateProject change le nom et l\'échéance', () {
      final p = DevTaskProvider();
      // copyWith crée une copie du projet avec seulement les champs changés.
      p.updateProject(
        p
            .projectById('p1')!
            .copyWith(name: 'Nouveau nom', dueDate: DateTime(2027, 5, 1)),
      );
      expect(p.projectById('p1')?.name, 'Nouveau nom');
      expect(p.projectById('p1')?.dueDate, DateTime(2027, 5, 1));
    });

    test('deleteProject supprime aussi ses tâches', () {
      final p = DevTaskProvider();
      p.deleteProject('p1'); // p1 a 4 tâches dans les données de démo
      expect(p.projectById('p1'), isNull);
      expect(p.tasksOf('p1'), isEmpty);
      expect(p.tasks.length, 3); // 7 - 4 = 3 tâches restantes
    });
  });
  // ===== fin Safae =====

  // ===== Kaoutar =====

  group('Kaoutar', () {
    test('addTask ajoute une tâche à un projet existant', () {
      final p = DevTaskProvider();

      final task = Task(id: 'test1', projectId: 'p3', title: 'Nouvelle tâche');

      final result = p.addTask(task);

      expect(result, isTrue);
      expect(p.tasks.any((t) => t.id == 'test1'), isTrue);
    });

    test('addTask refuse une tâche si le projet n existe pas', () {
      final p = DevTaskProvider();

      final task = Task(
        id: 'test2',
        projectId: 'inconnu',
        title: 'Nouvelle tâche',
      );

      final result = p.addTask(task);

      expect(result, isFalse);
      expect(p.tasks.any((t) => t.id == 'test2'), isFalse);
    });

    test('updateTask modifie une tâche existante', () {
      final p = DevTaskProvider();

      final original = p.tasks.first;

      final updated = original.copyWith(title: 'Titre modifié');

      p.updateTask(updated);

      expect(
        p.tasks.firstWhere((t) => t.id == original.id).title,
        'Titre modifié',
      );
    });
  });
  // ===== fin Kaoutar =====

  // ===== fin Kaoutar =====
}
