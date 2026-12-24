import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../core/password_hasher.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  Future<Database>? _database;

  Future<Database> get database {
    return _database ??= _openDatabase();
  }

  Future<Database> _openDatabase() async {
    final dbPath = await getDatabasesPath();

    return openDatabase(
      join(dbPath, 'cargo.db'),
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDatabase,
    );
  }

  Future<void> _createDatabase(
    Database db,
    int version,
  ) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        salt TEXT NOT NULL,
        role TEXT NOT NULL
          CHECK(role IN ('customer', 'admin'))
      )
    ''');

    await db.execute('''
      CREATE TABLE cargos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        tracking_code TEXT NOT NULL UNIQUE COLLATE NOCASE,
        description TEXT NOT NULL,
        weight REAL CHECK(weight > 0 AND weight <= 1000),
        price INTEGER CHECK(price >= 3000),
        status INTEGER NOT NULL DEFAULT 0
          CHECK(status BETWEEN 0 AND 4),
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE cargo_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cargo_id INTEGER NOT NULL,
        status INTEGER NOT NULL,
        changed_at TEXT NOT NULL,
        UNIQUE(cargo_id, status),
        FOREIGN KEY (cargo_id)
          REFERENCES cargos(id) ON DELETE CASCADE
      )
    ''');

    await _createAdmin(db);
  }

  Future<void> _createAdmin(Database db) async {
    final salt = PasswordHasher.createSalt();

    final passwordHash = await PasswordHasher.hashPassword(
      'CargoAdmin26',
      salt,
    );

    await db.insert('users', {
      'name': 'Карго админ',
      'phone': '99000000',
      'password_hash': passwordHash,
      'salt': salt,
      'role': 'admin',
    });
  }
}