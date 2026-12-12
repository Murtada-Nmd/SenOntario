import 'package:flutter_test/flutter_test.dart';
import 'package:senontario/main.dart';
import 'package:senontario/utils/validators.dart';

void main() {
  group('Tests des validators', () {
    test('Email valide', () {
      expect(Validators.email('test@example.com'), isNull);
    });

    test('Email invalide', () {
      expect(Validators.email('testexample'), isNotNull);
    });

    test('Mot de passe valide', () {
      expect(Validators.password('Password123'), isNull);
    });

    test('Mot de passe trop court', () {
      expect(Validators.password('123'), isNotNull);
    });

    test('Confirmation identique', () {
      expect(Validators.confirmPassword('Password123', 'Password123'), isNull);
    });

    test('Confirmation différente', () {
      expect(
        Validators.confirmPassword('Password123', 'Password456'),
        isNotNull,
      );
    });
  });

  testWidgets('Afficher la page de connexion', (WidgetTester tester) async {
    await tester.pumpWidget(const SenOntarioApp());
    await tester.pumpAndSettle();

    expect(find.text('SenOntario'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
  });
}
