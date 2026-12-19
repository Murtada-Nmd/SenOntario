import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/user.dart';

class DatabaseService {
  // Instance utilisée par l'application
  static final DatabaseService instance = DatabaseService();

  static const String databaseName = 'senontario.db';
  static const int databaseVersion = 1;
  static const String usersTable = 'users';

  final DatabaseFactory? _factory;
  final String? _databasePath;

  Future<Database>? _databaseFuture;

  // Les paramètres facultatifs permettent de tester
  // le service sans utiliser un appareil Android.
  DatabaseService({this._factory, this._databasePath});
  // Colonnes publiques du profil utilisateur.
  // Le hash du mot de passe n'est pas inclus.
  static const List<String> _userColumns = [
    'id',
    'name',
    'email',
    'phone',
    'city',
    'bio',
    'created_at',
  ];

  // Accéder à la base de données
  Future<Database> get database {
    return _databaseFuture ??= _openDatabase();
  }

  // Ouvrir ou créer la base de données
  Future<Database> _openDatabase() async {
    final factory = _factory ?? databaseFactory;

    // Sur le Web, SQLite utilise un nom de base, pas un chemin disque.
    final path =
        _databasePath ??
        (kIsWeb
            ? databaseName
            : p.join(await factory.getDatabasesPath(), databaseName));

    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: databaseVersion,
        onConfigure: _onConfigure,
        onCreate: _onCreate,
      ),
    );
  }

  // Activer les clés étrangères
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  // Création initiale des tables
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL COLLATE NOCASE UNIQUE,
        phone TEXT NOT NULL,
        city TEXT NOT NULL DEFAULT '',
        bio TEXT NOT NULL DEFAULT '',
        password_hash TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  // ==========================================
  // CREATE : Ajouter un utilisateur
  // ==========================================

  Future<int> insertUser(User user, {required String passwordHash}) async {
    final db = await database;

    final data = user.toMap();

    // SQLite génère automatiquement l'identifiant.
    data.remove('id');

    data['email'] = user.email.trim().toLowerCase();
    data['password_hash'] = passwordHash;

    return db.insert(
      usersTable,
      data,
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // ==========================================
  // READ : Rechercher un utilisateur par ID
  // ==========================================

  Future<User?> getUserById(int id) async {
    final db = await database;

    final results = await db.query(
      usersTable,
      columns: _userColumns,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (results.isEmpty) {
      return null;
    }

    return User.fromMap(results.first);
  }

  // ==========================================
  // READ : Rechercher un utilisateur par email
  // ==========================================

  Future<User?> getUserByEmail(String email) async {
    final db = await database;

    final results = await db.query(
      usersTable,
      columns: _userColumns,
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );

    if (results.isEmpty) {
      return null;
    }

    return User.fromMap(results.first);
  }

  // ==========================================
  // READ : Récupérer tous les utilisateurs
  // ==========================================

  Future<List<User>> getAllUsers() async {
    final db = await database;

    final results = await db.query(
      usersTable,
      columns: _userColumns,
      orderBy: 'name ASC',
    );

    return results.map((map) => User.fromMap(map)).toList();
  }

  // ==========================================
  // Vérifier si un email existe déjà
  // ==========================================

  Future<bool> emailExists(String email) async {
    final user = await getUserByEmail(email);

    return user != null;
  }

  // ==========================================
  // Récupérer le hash pour l'authentification
  // ==========================================

  Future<String?> getPasswordHashByEmail(String email) async {
    final db = await database;

    final results = await db.query(
      usersTable,
      columns: ['password_hash'],
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );

    if (results.isEmpty) {
      return null;
    }

    return results.first['password_hash'] as String;
  }

  // ==========================================
  // UPDATE : Modifier un utilisateur
  // ==========================================

  Future<int> updateUser(User user) async {
    if (user.id == null) {
      throw ArgumentError('L’identifiant utilisateur est obligatoire.');
    }

    final db = await database;

    return db.update(
      usersTable,
      {
        'name': user.name,
        'email': user.email.trim().toLowerCase(),
        'phone': user.phone,
        'city': user.city,
        'bio': user.bio,
      },
      where: 'id = ?',
      whereArgs: [user.id],
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // ==========================================
  // UPDATE : Modifier le hash du mot de passe
  // ==========================================

  Future<int> updatePasswordHash(int userId, String passwordHash) async {
    final db = await database;

    return db.update(
      usersTable,
      {'password_hash': passwordHash},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  // ==========================================
  // DELETE : Supprimer un utilisateur
  // ==========================================

  Future<int> deleteUser(int id) async {
    final db = await database;

    return db.delete(usersTable, where: 'id = ?', whereArgs: [id]);
  }

  // ==========================================
  // COUNT : Nombre total d'utilisateurs
  // ==========================================

  Future<int> countUsers() async {
    final db = await database;

    final result = await db.rawQuery('SELECT COUNT(*) FROM users');

    return Sqflite.firstIntValue(result) ?? 0;
  }

  // Fermer la connexion
  Future<void> close() async {
    final pendingDatabase = _databaseFuture;

    if (pendingDatabase != null) {
      try {
        final db = await pendingDatabase;
        await db.close();
      } finally {
        _databaseFuture = null;
      }
    }
  }
}
