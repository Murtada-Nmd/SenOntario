import 'package:flutter_test/flutter_test.dart';
import 'package:senontario/models/user.dart';

void main() {
  final user = User(
    id: 1,
    name: 'Moussa Diop',
    email: 'moussa@example.com',
    phone: '+1 416 555 0123',
    city: 'Toronto',
    bio: 'Etudiant en informatique',
    createdAt: DateTime(2026, 12, 14),
  );

  group('User Model Tests', () {
    // Test 1 : Création d'un utilisateur
    test('Create a User object', () {
      expect(user.id, 1);
      expect(user.name, 'Moussa Diop');
      expect(user.city, 'Toronto');
    });

    // Test 2 : Conversion vers SQLite
    test('Convert User to Map', () {
      final map = user.toMap();

      expect(map['id'], 1);
      expect(map['name'], 'Moussa Diop');
      expect(map['email'], 'moussa@example.com');
      expect(map['phone'], '+1 416 555 0123');
      expect(map['city'], 'Toronto');
      expect(map['created_at'], user.createdAt.toIso8601String());
    });

    // Test 3 : Récupération depuis SQLite
    test('Create User from Map', () {
      final result = User.fromMap(user.toMap());

      expect(result.id, user.id);
      expect(result.name, user.name);
      expect(result.email, user.email);
      expect(result.phone, user.phone);
      expect(result.city, user.city);
      expect(result.bio, user.bio);
      expect(result.createdAt, user.createdAt);
    });

    // Test 4 : Modification des informations
    test('Update User using copyWith', () {
      final updatedUser = user.copyWith(
        city: 'Ottawa',
        bio: 'Technicien informatique',
      );

      expect(updatedUser.city, 'Ottawa');
      expect(updatedUser.bio, 'Technicien informatique');
      expect(updatedUser.email, user.email);

      // Vérifier que l'objet original reste intact
      expect(user.city, 'Toronto');
    });

    // Test 5 : Utilisateur avant insertion dans SQLite
    test('New User has no ID before insertion', () {
      final newUser = User(
        name: 'Amadou Fall',
        email: 'amadou@example.com',
        phone: '+1 416 555 0456',
        createdAt: DateTime.now(),
      );

      expect(newUser.id, isNull);
      expect(newUser.toMap().containsKey('id'), isFalse);
      expect(newUser.city, '');
      expect(newUser.bio, '');
    });
  });
}
