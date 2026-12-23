import 'package:devtask/data/storage.dart';
import 'package:devtask/models/project.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('un projet créé est retrouvé après un redémarrage', () async {
    SharedPreferences.setMockInitialValues({});

    final first = await loadProvider();
    first.addProject(
      Project(id: 'x1', name: 'Sauvegardé', dueDate: DateTime(2027, 1, 15)),
    );
    first.deleteProject('p1');

    final second = await loadProvider();
    expect(second.projectById('x1')?.name, 'Sauvegardé');
    expect(second.projectById('x1')?.dueDate, DateTime(2027, 1, 15));
    expect(second.projectById('p1'), isNull);
    expect(second.tasksOf('p1'), isEmpty);
    expect(second.taskCount, first.taskCount);
  });
}
