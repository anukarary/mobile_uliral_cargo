import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/app_mode.dart';

class TokenStorage {
  final _storage = const FlutterSecureStorage();

  String get _key => 'logged_in_user_id_${AppMode.current.name}';

  Future<void> saveUserId(String userId) =>
      _storage.write(key: _key, value: userId);

  Future<String?> getUserId() => _storage.read(key: _key);

  Future<void> clear() async {
    await _storage.delete(key: 'logged_in_user_id_local');
    await _storage.delete(key: 'logged_in_user_id_firebase');
    await _storage.delete(key: 'logged_in_user_id');
  }
}
