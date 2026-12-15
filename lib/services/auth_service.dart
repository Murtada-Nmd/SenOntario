import 'package:sqflite/sqflite.dart';

import '../models/user.dart';
import '../utils/validators.dart';
import 'database_service.dart';
import 'password_service.dart';

// Exception personnalisée pour l'authentification
class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}

class AuthService {
  // Instance principale
  static final AuthService instance = AuthService();

  final DatabaseService _database;

  // Injection du service de base de données
  AuthService({DatabaseService? database})
    : _database = database ?? DatabaseService.instance;

  // ==========================================
  // INSCRIPTION
  // ==========================================

  Future<User> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final normalizedName = name.trim();
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedPhone = phone.trim();

    // Validation des informations
    final validationError =
        Validators.name(normalizedName) ??
        Validators.email(normalizedEmail) ??
        Validators.phone(normalizedPhone) ??
        Validators.password(password);

    if (validationError != null) {
      throw AuthException(validationError);
    }

    // Vérifier si l'adresse existe déjà
    final exists = await _database.emailExists(normalizedEmail);

    if (exists) {
      throw const AuthException('Cette adresse e-mail est déjà utilisée.');
    }

    // Protection du mot de passe
    final passwordHash = await PasswordService.hashPassword(password);

    // Création du modèle utilisateur
    final user = User(
      name: normalizedName,
      email: normalizedEmail,
      phone: normalizedPhone,
      createdAt: DateTime.now(),
    );

    try {
      // Insertion dans SQLite
      final userId = await _database.insertUser(
        user,
        passwordHash: passwordHash,
      );

      // Retourner l'utilisateur avec son nouvel ID
      return user.copyWith(id: userId);
    } on DatabaseException catch (error) {
      // Protection supplémentaire contre les doublons
      if (error.isUniqueConstraintError()) {
        throw const AuthException('Cette adresse e-mail est déjà utilisée.');
      }

      // Propager les autres erreurs SQLite
      rethrow;
    }
  }

  // ==========================================
  // CONNEXION
  // ==========================================

  Future<User> login({required String email, required String password}) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (normalizedEmail.isEmpty || password.isEmpty) {
      throw const AuthException(
        'Veuillez renseigner votre e-mail et votre mot de passe.',
      );
    }

    // Rechercher l'utilisateur
    final user = await _database.getUserByEmail(normalizedEmail);

    if (user == null) {
      throw const AuthException('Adresse e-mail ou mot de passe incorrect.');
    }

    // Récupérer le hash enregistré
    final storedHash = await _database.getPasswordHashByEmail(normalizedEmail);

    if (storedHash == null) {
      throw const AuthException('Adresse e-mail ou mot de passe incorrect.');
    }

    // Vérifier le mot de passe
    final isValid = await PasswordService.verifyPassword(password, storedHash);

    if (!isValid) {
      throw const AuthException('Adresse e-mail ou mot de passe incorrect.');
    }

    return user;
  }

  // ==========================================
  // RECHERCHE D'UN UTILISATEUR
  // ==========================================

  Future<User?> getUserById(int id) {
    return _database.getUserById(id);
  }

  // ==========================================
  // VERIFICATION D'UNE ADRESSE EMAIL
  // ==========================================

  Future<bool> emailExists(String email) {
    return _database.emailExists(email.trim().toLowerCase());
  }
}
