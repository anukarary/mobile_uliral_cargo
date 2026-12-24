import 'package:sqflite/sqflite.dart';
import '../models/app_user.dart';
import '../core/validators.dart';
import '../core/password_hasher.dart';
import 'local/app_database.dart';
import 'local/token_storage.dart';

class AuthRepository {
  final _database = AppDatabase.instance;
  final _storage = TokenStorage();

  // Бүртгүүлэх
  Future<AppUser> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    final error = Validators.name(name) ??
        Validators.phone(phone) ??
        Validators.password(password);

    if (error != null) {
      throw Exception(error);
    }

    final db = await _database.database;

    final salt = PasswordHasher.createSalt();

    final passwordHash =
        await PasswordHasher.hashPassword(password, salt);

    try {
      final id = await db.insert('users', {
        'name': name.trim(),
        'phone': phone.trim(),
        'password_hash': passwordHash,
        'salt': salt,
        'role': 'customer',
      });

      final user = AppUser(
        id: id.toString(),
        name: name.trim(),
        phone: phone.trim(),
        role: UserRole.customer,
      );

      await _storage.saveUserId(user.id);

      return user;
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw Exception('Энэ утасны дугаар бүртгэлтэй байна');
      }
      rethrow;
    }
  }

  // Нэвтрэх
  Future<AppUser> login({
    required String phone,
    required String password,
  }) async {
    final db = await _database.database;

    final result = await db.query(
      'users',
      where: 'phone = ?',
      whereArgs: [phone.trim()],
      limit: 1,
    );

    if (result.isEmpty) {
      throw Exception('Утас эсвэл нууц үг буруу байна');
    }

    final row = result.first;

    final passwordHash =
        await PasswordHasher.hashPassword(
      password,
      row['salt'] as String,
    );

    if (passwordHash != row['password_hash']) {
      throw Exception('Утас эсвэл нууц үг буруу байна');
    }

    final user = AppUser.fromMap(row);

    await _storage.saveUserId(user.id);

    return user;
  }

  // Өмнөх session сэргээх
  Future<AppUser?> getCurrentUser() async {
    final userId = await _storage.getUserId();

    if (userId == null) {
      return null;
    }

    final db = await _database.database;

    final result = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );

    if (result.isEmpty) {
      await _storage.clear();
      return null;
    }

    return AppUser.fromMap(result.first);
  }

  // Гарах
  Future<void> logout() async {
    await _storage.clear();
  }
}