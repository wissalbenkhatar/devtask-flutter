// Un group() par membre : n'écris QUE dans ton group.

import 'package:devtask/models/project.dart';
import 'package:devtask/models/task.dart';
import 'package:devtask/providers/devtask_provider.dart';
import 'package:flutter_test/flutter_test.dart';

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
    // TODO Wissal
  });
  // ===== fin Wissal =====

  // ===== Marawa =====
  group('Marawa', () {
    // TODO Marawa
  });
  // ===== fin Marawa =====

  // ===== Safae =====
  group('Safae', () {
    final nouveau = Project(id: 'x', name: 'Test', dueDate: DateTime(2027, 1, 1));

    test('addProject ajoute le projet', () {
      final p = DevTaskProvider();
      p.addProject(nouveau);
      expect(p.projects.length, 4); // 3 projets de démo + 1
      expect(p.projectById('x')?.name, 'Test');
    });

    test('updateProject change le nom et l\'échéance', () {
      final p = DevTaskProvider();
      // copyWith crée une copie du projet avec seulement les champs changés.
      p.updateProject(p
          .projectById('p1')!
          .copyWith(name: 'Nouveau nom', dueDate: DateTime(2027, 5, 1)));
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
    // TODO Kaoutar
  });
  // ===== fin Kaoutar =====
}
