import 'package:firebase_auth/firebase_auth.dart';

import '../core/app_mode.dart';
import '../core/validators.dart';
import '../core/password_hasher.dart';
import '../models/app_user.dart';

import 'local/app_database.dart';
import 'local/token_storage.dart';
import 'firebase/cloud_auth_repository.dart';

class AuthRepository {
  final _database = AppDatabase.instance;
  final _storage = TokenStorage();
  late final _cloud = CloudAuthRepository();

  Future<Map<String, dynamic>?> _findUser(String phone) async {
    final db = await _database.database;
    final rows = await db.query(
      'users',
      where: 'phone = ?',
      whereArgs: [phone],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<AppUser> _insertLocalUser({
    required String name,
    required String phone,
    required String password,
    required String role,
  }) async {
    final db = await _database.database;
    final salt = PasswordHasher.createSalt();
    final hash = await PasswordHasher.hashPassword(password, salt);
    final id = await db.insert('users', {
      'name': name,
      'phone': phone,
      'password_hash': hash,
      'salt': salt,
      'role': role,
    });
    final user = AppUser.fromMap({
      'id': id,
      'name': name,
      'phone': phone,
      'role': role,
    });
    await _storage.saveUserId(user.id);
    return user;
  }

  Future<bool> _matchesPassword(
    Map<String, dynamic> row,
    String password,
  ) async {
    final hash = await PasswordHasher.hashPassword(
      password,
      row['salt'] as String,
    );
    return hash == row['password_hash'];
  }

  // Firebase role is authoritative in Firebase mode.
  // Existing local credentials are preserved.
  Future<AppUser> _saveCloudProfile(
    Map<String, dynamic> profile,
    String password,
  ) async {
    final phone = profile['phone'] as String;
    final name = profile['name'] as String;
    final role = profile['role'] as String;
    if (role != 'customer' && role != 'admin') {
      throw Exception('Хэрэглэгчийн роль буруу байна.');
    }
    final existing = await _findUser(phone);
    if (existing == null) {
      // The cloud role is not a way to create a new local admin.
      final stored = await _insertLocalUser(
        name: name,
        phone: phone,
        password: password,
        role: 'customer',
      );
      return AppUser(
        id: stored.id,
        name: name,
        phone: phone,
        role: UserRole.values.byName(role),
      );
    }
    final user = AppUser.fromMap({
      ...existing,
      'name': name,
      'role': role,
    });
    await _storage.saveUserId(user.id);
    return user;
  }

  Future<AppUser> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    name = name.trim();
    phone = phone.trim();
    final error = Validators.name(name) ??
        Validators.phone(phone) ??
        Validators.password(password);
    if (error != null) throw Exception(error);

    if (phone == '99000000') {
      throw Exception('Энэ утасны дугаар бүртгэлтэй байна.');
    }

    if (!AppMode.isFirebase) {
      if (await _findUser(phone) != null) {
        throw Exception('Энэ утасны дугаар бүртгэлтэй байна.');
      }
      return _insertLocalUser(
        name: name,
        phone: phone,
        password: password,
        role: 'customer',
      );
    }

    try {
      final profile = await _cloud.register(
        name: name,
        phone: phone,
        password: password,
      );
      return await _saveCloudProfile(profile, password);
    } on FirebaseAuthException catch (e) {
      throw Exception(_firebaseError(e.code));
    } catch (_) {
      await logout();
      rethrow;
    }
  }

  Future<AppUser> login({
    required String phone,
    required String password,
  }) async {
    phone = phone.trim();
    final error = Validators.phone(phone) ??
        Validators.password(password);
    if (error != null) throw Exception(error);

    final existing = await _findUser(phone);

    if (!AppMode.isFirebase) {
      if (existing == null ||
          !await _matchesPassword(existing, password)) {
        throw Exception('Утасны дугаар эсвэл нууц үг буруу байна.');
      }
      final user = AppUser.fromMap(existing);
      await _storage.saveUserId(user.id);
      return user;
    }

    try {
      Map<String, dynamic> profile;
      try {
        profile = await _cloud.login(
          phone: phone,
          password: password,
        );
      } on FirebaseAuthException catch (e) {
        // Existing verified SQLite customers may create their first
        // Firebase account, but cannot claim an existing cloud account.
        final authFailed = e.code == 'user-not-found' ||
            e.code == 'invalid-credential' ||
            e.code == 'wrong-password';
        if (existing == null ||
            existing['role'] != 'customer' ||
            !authFailed ||
            !await _matchesPassword(existing, password)) {
          rethrow;
        }
        profile = await _cloud.register(
          name: existing['name'] as String,
          phone: phone,
          password: password,
        );
      }
      if (profile['phone'] != phone) {
        throw Exception('Хэрэглэгчийн мэдээлэл тохирохгүй байна.');
      }
      return await _saveCloudProfile(profile, password);
    } on FirebaseAuthException catch (e) {
      await logout();
      throw Exception(_firebaseError(e.code));
    } catch (_) {
      await logout();
      rethrow;
    }
  }

  Future<AppUser?> getCurrentUser() async {
    final userId = await _storage.getUserId();
    if (userId == null) return null;
    final db = await _database.database;
    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    if (!AppMode.isFirebase) {
      return AppUser.fromMap(rows.first);
    }

    if (_cloud.currentUid == null) return null;
    final profile = await _cloud.getCurrentProfile();
    if (profile == null ||
        profile['phone'] != rows.first['phone'] ||
        (profile['role'] != 'admin' && profile['role'] != 'customer')) {
      await logout();
      return null;
    }

    return AppUser.fromMap({
      ...rows.first,
      'name': profile['name'],
      'role': profile['role'],
    });
  }

  Future<void> logout() async {
    try {
      // Signing out of Firebase is local; no network is needed.
      if (AppMode.firebaseAvailable) await _cloud.logout();
    } finally {
      await _storage.clear();
    }
  }

  String _firebaseError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Энэ утасны дугаар Firebase-д бүртгэлтэй байна.';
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
