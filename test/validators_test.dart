// Un group() par membre concernée : n'écris QUE dans ton group.
import 'package:devtask/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // ===== Safae =====
  group('Safae', () {
    test('nom vide ou fait d\'espaces refusé', () {
      expect(validateProjectName(''), isNotNull); //vide : message d'erreur
      expect(validateProjectName('   '), isNotNull); //espaces seuls : refusé
      expect(validateProjectName('Site web'), isNull); //nom correct : valide
    });

    test('échéance obligatoire', () {
      expect(validateDueDate(null), isNotNull); // pas de date : refusé
      expect(validateDueDate(DateTime(2027, 1, 1)), isNull); // date : valide
    });
  });
  // ===== fin Safae =====

  // ===== Kaoutar =====
  group('Kaoutar', () {
    test('titre vide ou composé d’espaces refusé', () {
      expect(validateTaskTitle(''), isNotNull);
      expect(validateTaskTitle('   '), isNotNull);
      expect(validateTaskTitle(null), isNotNull);
    });

    test('titre valide accepté', () {
      expect(validateTaskTitle('Créer une tâche'), isNull);
    });
  });
  // ===== fin Kaoutar =====
}
