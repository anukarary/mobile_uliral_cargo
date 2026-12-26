import 'package:firebase_auth/firebase_auth.dart';

import '../core/validators.dart';
import '../core/password_hasher.dart';
import '../models/app_user.dart';

import 'local/app_database.dart';
import 'local/token_storage.dart';
import 'firebase/cloud_auth_repository.dart';

class AuthRepository {
  final _database = AppDatabase.instance;
  final _storage = TokenStorage();
  final _cloud = CloudAuthRepository();

  Future<Map<String, dynamic>?> _findUser(
    String phone,
  ) async {
    final db = await _database.database;

    final rows = await db.query(
      'users',
      where: 'phone = ?',
      whereArgs: [phone],
      limit: 1,
    );

    return rows.isEmpty ? null : rows.first;
  }

  // Firebase хэрэглэгчийн мэдээллийг SQLite-д хадгалах
  Future<AppUser> _saveLocalProfile(
    Map<String, dynamic> profile,
    String password,
  ) async {
    final db = await _database.database;

    final phone = profile['phone'] as String;
    final name = profile['name'] as String;
    final role = profile['role'] as String;

    if (role != 'customer' && role != 'admin') {
      throw Exception('Хэрэглэгчийн роль буруу байна.');
    }

    final existing = await _findUser(phone);

    if (existing != null) {
      await db.update(
        'users',
        {
          'name': name,
          'role': role,
        },
        where: 'id = ?',
        whereArgs: [existing['id']],
      );

      final user = AppUser.fromMap({
        ...existing,
        'name': name,
        'role': role,
      });

      await _storage.saveUserId(user.id);

      return user;
    }

    final salt = PasswordHasher.createSalt();

    final hash = await PasswordHasher.hashPassword(
      password,
      salt,
    );

    final id = await db.insert(
      'users',
      {
        'name': name,
        'phone': phone,
        'password_hash': hash,
        'salt': salt,
        'role': role,
      },
    );

    final user = AppUser.fromMap({
      'id': id,
      'name': name,
      'phone': phone,
      'role': role,
    });

    await _storage.saveUserId(user.id);

    return user;
  }

  // Бүртгүүлэх
  Future<AppUser> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    name = name.trim();
    phone = phone.trim();

    final error =
        Validators.name(name) ??
        Validators.phone(phone) ??
        Validators.password(password);

    if (error != null) {
      throw Exception(error);
    }

    if (phone == '99000000' ||
        await _findUser(phone) != null) {
      throw Exception(
        'Энэ утасны дугаар бүртгэлтэй байна.',
      );
    }

    try {
      final profile = await _cloud.register(
        name: name,
        phone: phone,
        password: password,
      );

      return await _saveLocalProfile(
        profile,
        password,
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(_firebaseError(e.code));
    } catch (_) {
      await _cloud.logout();
      rethrow;
    }
  }

  // Нэвтрэх
  Future<AppUser> login({
    required String phone,
    required String password,
  }) async {
    phone = phone.trim();

    final error =
        Validators.phone(phone) ??
        Validators.password(password);

    if (error != null) {
      throw Exception(error);
    }

    final existing = await _findUser(phone);

    // Өмнөх SQLite бүртгэл байвал нууц үгийг шалгана
    if (existing != null) {
      final hash = await PasswordHasher.hashPassword(
        password,
        existing['salt'] as String,
      );

      if (hash != existing['password_hash']) {
        throw Exception('Нууц үг буруу байна.');
      }
    }

    try {
      Map<String, dynamic> profile;

      try {
        profile = await _cloud.login(
          phone: phone,
          password: password,
        );
      } on FirebaseAuthException catch (e) {
        // Firebase холбохоос өмнө SQLite-д
        // бүртгүүлсэн хэрэглэгчийг шилжүүлэх
        final canMigrate =
            existing != null &&
            existing['role'] == 'customer' &&
            (
              e.code == 'user-not-found' ||
              e.code == 'invalid-credential' ||
              e.code == 'wrong-password'
            );

        if (!canMigrate) {
          rethrow;
        }

        profile = await _cloud.register(
          name: existing['name'] as String,
          phone: phone,
          password: password,
        );
      }

      if (profile['phone'] != phone) {
        throw Exception(
          'Хэрэглэгчийн мэдээлэл тохирохгүй байна.',
        );
      }

      return await _saveLocalProfile(
        profile,
        password,
      );
    } on FirebaseAuthException catch (e) {
      await _cloud.logout();

      throw Exception(_firebaseError(e.code));
    } catch (_) {
      await _cloud.logout();
      rethrow;
    }
  }

  // Нэвтэрсэн хэрэглэгчийг сэргээх
  Future<AppUser?> getCurrentUser() async {
    final userId = await _storage.getUserId();

    if (userId == null || _cloud.currentUid == null) {
      return null;
    }

    final db = await _database.database;

    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    final user = AppUser.fromMap(rows.first);

    final profile = await _cloud.getCurrentProfile();

    if (profile == null ||
        profile['phone'] != user.phone ||
        profile['role'] != user.role.name) {
      await logout();
      return null;
    }

    return user;
  }

  // Гарах
  Future<void> logout() async {
    await _cloud.logout();
    await _storage.clear();
  }

  String _firebaseError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Энэ утасны дугаар бүртгэлтэй байна.';

      case 'weak-password':
        return 'Нууц үг хамгийн багадаа 6 тэмдэгт байна.';

      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Утасны дугаар эсвэл нууц үг буруу байна.';

      case 'network-request-failed':
        return 'Интернэт холболтоо шалгана уу.';

      case 'too-many-requests':
        return 'Түр хүлээгээд дахин оролдоно уу.';

      default:
        return 'Нэвтрэлтийн алдаа: $code';
    }
  }
}