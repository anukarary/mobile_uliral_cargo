import 'package:flutter/foundation.dart';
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

  // Session сэргээх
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

  // Нэвтрэх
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

  // Бүртгүүлэх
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

  // Гарах
  Future<void> logout() async {
    try {
      await _repository.logout();
      _user = null;
      _error = null;
    } catch (e) {
      _error = e.toString();
    }

    notifyListeners();
  }
}