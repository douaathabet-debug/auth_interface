import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

// Exception li nraj3ouha ki fama erreur (email mawjoud, mot de passe ghalet...)
class DbException implements Exception {
  final String message;
  DbException(this.message);

  @override
  String toString() => message;
}

// Houni 3malna class mta3 gestion base de donnees SQLite
// (utilisateurs + contacts), kol chay fi application bidha, bidoun serveur
class DatabaseHelper {
  // Instance wa7da mel database
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  // Utilisateur connecté (id, firstName, lastName, email)
  Map<String, dynamic>? currentUser;

  // Constructeur privé
  DatabaseHelper._init();

  // Fonction bech n7ellou database
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDB('repertoire.db');

    return _database!;
  }

  // Fonction création database
  Future<Database> _initDB(String fileName) async {
    String dbPath;

    // Ken application tekhdem 3al Chrome
    if (kIsWeb) {
      dbPath = fileName;
    } else {
      // Ken application tekhdem 3al Android
      final dbDirectory = await getDatabasesPath();
      dbPath = join(dbDirectory, fileName);
    }

    return await openDatabase(
      dbPath,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },

      // Création des tables
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            first_name TEXT NOT NULL,
            last_name TEXT NOT NULL,
            email TEXT NOT NULL UNIQUE,
            password_hash TEXT NOT NULL,
            password_salt TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE contacts (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            phone TEXT NOT NULL,
            email TEXT NOT NULL,
            FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  // ---------- Authentification ----------

  // Hash du mot de passe (sel + SHA-256)
  String _hash(String password, String salt) {
    return sha256.convert(utf8.encode('$salt:$password')).toString();
  }

  String _newSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  // Inscription
  Future<void> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final db = await database;
    final cleanEmail = email.trim().toLowerCase();

    final existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [cleanEmail],
    );

    if (existing.isNotEmpty) {
      throw DbException('Cet email est déjà utilisé');
    }

    final salt = _newSalt();

    await db.insert('users', {
      'first_name': firstName.trim(),
      'last_name': lastName.trim(),
      'email': cleanEmail,
      'password_hash': _hash(password, salt),
      'password_salt': salt,
    });
  }

  // Connexion
  Future<void> login(String email, String password) async {
    final db = await database;

    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
    );

    if (rows.isEmpty ||
        rows.first['password_hash'] !=
            _hash(password, rows.first['password_salt'] as String)) {
      throw DbException('Email ou mot de passe incorrect');
    }

    final user = rows.first;
    currentUser = {
      'id': user['id'],
      'firstName': user['first_name'],
      'lastName': user['last_name'],
      'email': user['email'],
    };
  }

  // Déconnexion
  Future<void> logout() async {
    currentUser = null;
  }

  int get _userId {
    final user = currentUser;
    if (user == null) {
      throw DbException('Veuillez vous reconnecter');
    }
    return user['id'] as int;
  }

  // ---------- Contacts ----------

  // Fonction récupérer les contacts de l'utilisateur connecté
  Future<List<Map<String, dynamic>>> getContacts() async {
    final db = await database;

    return await db.query(
      'contacts',
      where: 'user_id = ?',
      whereArgs: [_userId],
      orderBy: 'name COLLATE NOCASE',
    );
  }

  // Fonction ajout contact
  Future<void> addContact(String name, String phone, String email) async {
    final db = await database;

    await db.insert('contacts', {
      'user_id': _userId,
      'name': name,
      'phone': phone,
      'email': email,
    });
  }

  // Fonction modifier contact
  Future<void> updateContact(
    int id,
    String name,
    String phone,
    String email,
  ) async {
    final db = await database;

    await db.update(
      'contacts',
      {'name': name, 'phone': phone, 'email': email},
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, _userId],
    );
  }

  // Fonction supprimer contact
  Future<void> deleteContact(int id) async {
    final db = await database;

    await db.delete(
      'contacts',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, _userId],
    );
  }
}
