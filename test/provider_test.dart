// Un group() par membre : n'écris QUE dans ton group.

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
    // TODO Safae
  });
  // ===== fin Safae =====

  // ===== Kaoutar =====
  group('Kaoutar', () {
    // TODO Kaoutar
  });
  // ===== fin Kaoutar =====
}
