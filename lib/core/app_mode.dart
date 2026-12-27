import 'package:flutter_secure_storage/flutter_secure_storage.dart';

enum DataMode { local, firebase }

class AppMode {
  static const _storage = FlutterSecureStorage();
  static const _key = 'cargo_data_mode';
  static DataMode _current = DataMode.local;
  static bool _firebaseAvailable = false;

  static DataMode get current => _current;
  static bool get isFirebase => _current == DataMode.firebase;
  static bool get firebaseAvailable => _firebaseAvailable;

  static DataMode parseMode(String? saved) =>
      saved == DataMode.firebase.name ? DataMode.firebase : DataMode.local;

  static Future<void> initialize() async {
    _current = parseMode(await _storage.read(key: _key));
  }

  static void setFirebaseAvailability(bool available) {
    _firebaseAvailable = available;
    if (!available) _current = DataMode.local;
  }

  static Future<void> select(DataMode mode) async {
    if (mode == DataMode.firebase && !_firebaseAvailable) {
      throw Exception('Firebase тохиргоо бэлэн биш байна.');
    }
    await _storage.write(key: _key, value: mode.name);
    _current = mode;
  }
}
