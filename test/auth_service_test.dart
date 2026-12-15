import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:senontario/models/user.dart';
import 'package:senontario/services/auth_service.dart';
import 'package:senontario/services/database_service.dart';
import 'package:senontario/services/password_service.dart';

void main() {
  late DatabaseService database;
  late AuthService auth;

  const name = 'Moussa Diop';
  const email = 'moussa@example.com';
  const phone = '+1 416 555 0123';
  const password = 'SenOntario123!';

  // Initialisation SQLite FFI
  setUpAll(() {
    sqfliteFfiInit();
  });

  // Base indépendante pour chaque test
  setUp(() async {
    database = DatabaseService(
      factory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );

    auth = AuthService(database: database);

    await database.database;
  });

  // Fermeture après chaque test
  tearDown(() async {
    await database.close();
  });

  // Fonction réutilisable pour créer un compte
  Future<User> registerUser() {
    return auth.register(
      name: name,
      email: email,
      phone: phone,
      password: password,
    );
  }

  group('Auth Service Tests', () {
    // Test 1 : Inscription réussie
    test('Register a new user', () async {
      final user = await registerUser();

      expect(user.id, isNotNull);
      expect(user.name, name);
      expect(user.email, email);
      expect(user.phone, phone);

      expect(await database.countUsers(), 1);
    });

    // Test 2 : Protection du mot de passe
    test('Store a protected password', () async {
      await registerUser();

      final storedHash = await database.getPasswordHashByEmail(email);

      expect(storedHash, isNotNull);
      expect(storedHash, isNot(password));

      expect(
        await PasswordService.verifyPassword(password, storedHash!),
        isTrue,
      );
    });

    // Test 3 : Refuser un email déjà utilisé
    test('Reject duplicate email', () async {
      await registerUser();

      await expectLater(
        auth.register(
          name: 'Amadou Fall',
          email: 'MOUSSA@EXAMPLE.COM',
          phone: phone,
          password: password,
        ),
        throwsA(isA<AuthException>()),
      );

      expect(await database.countUsers(), 1);
    });

    // Test 4 : Refuser une adresse email invalide
    test('Reject invalid email', () async {
      await expectLater(
        auth.register(
          name: name,
          email: 'invalid-email',
          phone: phone,
          password: password,
        ),
        throwsA(isA<AuthException>()),
      );

      expect(await database.countUsers(), 0);
    });

    // Test 5 : Refuser un mot de passe trop court
    test('Reject short password', () async {
      await expectLater(
        auth.register(name: name, email: email, phone: phone, password: '123'),
        throwsA(isA<AuthException>()),
      );

      expect(await database.countUsers(), 0);
    });

    // Test 6 : Connexion réussie
    test('Login with valid credentials', () async {
      final registeredUser = await registerUser();

      final loggedUser = await auth.login(email: email, password: password);

      expect(loggedUser.id, registeredUser.id);
      expect(loggedUser.name, name);
      expect(loggedUser.email, email);
    });

    // Test 7 : Mot de passe incorrect
    test('Reject incorrect password', () async {
      await registerUser();

      await expectLater(
        auth.login(email: email, password: 'WrongPassword123'),
        throwsA(isA<AuthException>()),
      );
    });

    // Test 8 : Utilisateur inexistant
    test('Reject unknown user', () async {
      await expectLater(
        auth.login(email: 'unknown@example.com', password: password),
        throwsA(isA<AuthException>()),
      );
    });

    // Test 9 : Normalisation de l'adresse email
    test('Normalize email address', () async {
      final user = await auth.register(
        name: name,
        email: ' MOUSSA@EXAMPLE.COM ',
        phone: phone,
        password: password,
      );

      expect(user.email, email);

      final loggedUser = await auth.login(
        email: ' MOUSSA@EXAMPLE.COM ',
        password: password,
      );

      expect(loggedUser.id, user.id);
    });

    // Test 10 : Récupération du compte
    test('Retrieve user by ID', () async {
      final registeredUser = await registerUser();

      final result = await auth.getUserById(registeredUser.id!);

      expect(result, isNotNull);
      expect(result!.name, name);
      expect(result.email, email);
    });

    // Test 11 : Vérifier la disponibilité d'un email
    test('Check email availability', () async {
      expect(await auth.emailExists(email), isFalse);

      await registerUser();

      expect(await auth.emailExists(email), isTrue);

      expect(await auth.emailExists('unknown@example.com'), isFalse);
    });

    // Test 12 : Refuser les identifiants vides
    test('Reject empty credentials', () async {
      await expectLater(
        auth.login(email: '', password: ''),
        throwsA(isA<AuthException>()),
      );
    });
  });
}
