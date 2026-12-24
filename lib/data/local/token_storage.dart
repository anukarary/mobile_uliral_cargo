import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  final _storage = const FlutterSecureStorage();

  static const _key = 'logged_in_user_id';

  Future<void> saveUserId(String userId) async {
    await _storage.write(
      key: _key,
      value: userId,
    );
  }

  Future<String?> getUserId() async {
    return await _storage.read(key: _key);
  }

  Future<void> clear() async {
    await _storage.delete(key: _key);
  }
}