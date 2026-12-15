import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:senontario/models/user.dart';
import 'package:senontario/services/database_service.dart';

void main() {
  late DatabaseService service;

  const testHash = 'test-only-hash';

  final user = User(
    name: 'Moussa Diop',
    email: 'moussa@example.com',
    phone: '+1 416 555 0123',
    city: 'Toronto',
    createdAt: DateTime(2026, 12, 14),
  );

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    service = DatabaseService(
      factory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );

    await service.database;
  });

  tearDown(() async {
    await service.close();
  });

  // Test 1 : Création de la table
  test('Create users table', () async {
    final db = await service.database;

    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master "
      "WHERE type = 'table' AND name = 'users'",
    );

    expect(tables.length, 1);
  });

  // Test 2 : Insertion
  test('Insert user', () async {
    final id = await service.insertUser(user, passwordHash: testHash);

    final result = await service.getUserById(id);

    expect(id, greaterThan(0));
    expect(result, isNotNull);
    expect(result!.name, user.name);
  });

  // Test 3 : Recherche par email
  test('Find user by email', () async {
    await service.insertUser(user, passwordHash: testHash);

    final result = await service.getUserByEmail(' MOUSSA@EXAMPLE.COM ');

    expect(result, isNotNull);
    expect(result!.email, user.email);
  });

  // Test 4 : Vérifier l'existence
  test('Check email existence', () async {
    await service.insertUser(user, passwordHash: testHash);

    expect(await service.emailExists(user.email), isTrue);

    expect(await service.emailExists('unknown@example.com'), isFalse);
  });

  // Test 5 : Refuser les doublons
  test('Reject duplicate email', () async {
    await service.insertUser(user, passwordHash: testHash);

    await expectLater(
      service.insertUser(
        user.copyWith(email: 'MOUSSA@EXAMPLE.COM'),
        passwordHash: testHash,
      ),
      throwsA(isA<DatabaseException>()),
    );

    expect(await service.countUsers(), 1);
  });

  // Test 6 : Liste et comptage
  test('List and count users', () async {
    await service.insertUser(user, passwordHash: testHash);

    await service.insertUser(
      user.copyWith(name: 'Amadou Fall', email: 'amadou@example.com'),
      passwordHash: testHash,
    );

    final users = await service.getAllUsers();

    expect(users.length, 2);
    expect(users.first.name, 'Amadou Fall');
    expect(await service.countUsers(), 2);
  });

  // Test 7 : Modification du profil
  test('Update user', () async {
    final id = await service.insertUser(user, passwordHash: testHash);

    final rows = await service.updateUser(
      user.copyWith(id: id, city: 'Ottawa'),
    );

    final result = await service.getUserById(id);

    expect(rows, 1);
    expect(result!.city, 'Ottawa');

    expect(await service.getPasswordHashByEmail(user.email), testHash);
  });

  // Test 8 : Modification du hash
  test('Update password hash', () async {
    final id = await service.insertUser(user, passwordHash: testHash);

    expect(await service.getPasswordHashByEmail(user.email), testHash);

    final rows = await service.updatePasswordHash(id, 'new-test-hash');

    expect(rows, 1);

    expect(await service.getPasswordHashByEmail(user.email), 'new-test-hash');
  });

  // Test 9 : Suppression
  test('Delete user', () async {
    final id = await service.insertUser(user, passwordHash: testHash);

    final rows = await service.deleteUser(id);

    expect(rows, 1);
    expect(await service.getUserById(id), isNull);
    expect(await service.countUsers(), 0);
  });

  // Test 10 : Utilisateur inexistant
  test('Unknown user', () async {
    expect(await service.getUserById(999), isNull);

    expect(await service.getUserByEmail('unknown@example.com'), isNull);
  });
}
