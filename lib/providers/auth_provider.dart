import 'package:flutter/foundation.dart';
import '../core/app_mode.dart';
import '../data/auth_repository.dart';
import '../models/app_user.dart';

class AuthProvider extends ChangeNotifier {
  final _repository = AuthRepository();

  AppUser? _user;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _error;

  AppUser? get user => _user;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  String? get error => _error;
  bool get isLoggedIn => _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;
  DataMode get mode => AppMode.current;

  Future<void> initialize() async {
    try {
      _user = await _repository.getCurrentUser();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<bool> selectMode(DataMode mode) async {
    if (_isLoading || _user != null) return false;
    if (AppMode.current == mode) return true;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      // No old local or Firebase session may cross into the other mode.
      await _repository.logout();
      await AppMode.select(mode);
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String phone, String password) async {
    if (_isLoading) return false;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _user = await _repository.login(
        phone: phone,
        password: password,
      );
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register(
    String name,
    String phone,
    String password,
  ) async {
    if (_isLoading) return false;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _user = await _repository.register(
        name: name,
        phone: phone,
        password: password,
      );
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      await _repository.logout();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _user = null;
      notifyListeners();
    }
  }
}
