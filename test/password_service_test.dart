import 'package:flutter_test/flutter_test.dart';
import 'package:senontario/services/password_service.dart';

void main() {
  const password = 'SenOntario123!';

  late String storedHash;

  setUpAll(() async {
    storedHash = await PasswordService.hashPassword(password);
  });

  group('Password Service Tests', () {
    // Test 1 : Le mot de passe n'est pas stocké en clair
    test('Hash password securely', () {
      expect(storedHash, isNotEmpty);
      expect(storedHash, isNot(password));
      expect(storedHash.contains(password), isFalse);
    });

    // Test 2 : Vérification du format
    test('Check password hash format', () {
      final parts = storedHash.split(r'$');

      expect(parts.length, 4);
      expect(parts[0], 'pbkdf2_sha256');
      expect(parts[1], '600000');
    });

    // Test 3 : Mot de passe correct
    test('Verify correct password', () async {
      final result = await PasswordService.verifyPassword(password, storedHash);

      expect(result, isTrue);
    });

    // Test 4 : Mot de passe incorrect
    test('Reject incorrect password', () async {
      final result = await PasswordService.verifyPassword(
        'WrongPassword123',
        storedHash,
      );

      expect(result, isFalse);
    });

    // Test 5 : Sel aléatoire
    test('Generate different hashes for same password', () async {
      final secondHash = await PasswordService.hashPassword(password);

      expect(secondHash, isNot(storedHash));

      expect(
        await PasswordService.verifyPassword(password, secondHash),
        isTrue,
      );
    });

    // Test 6 : Hash invalide
    test('Reject invalid stored hash', () async {
      final result = await PasswordService.verifyPassword(
        password,
        'invalid-hash',
      );

      expect(result, isFalse);
    });

    // Test 7 : Mot de passe vide
    test('Reject empty password', () async {
      await expectLater(PasswordService.hashPassword(''), throwsArgumentError);

      expect(await PasswordService.verifyPassword('', storedHash), isFalse);
    });
  });
}
