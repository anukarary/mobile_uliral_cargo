import 'package:sqflite/sqflite.dart';

import '../core/validators.dart';
import '../models/app_user.dart';
import '../models/cargo.dart';
import '../models/cargo_history.dart';

import 'local/cargo_dao.dart';
import 'auth_repository.dart';

class CargoRepository {
  final _dao = CargoDao();
  final _auth = AuthRepository();

  // Нэвтэрсэн хэрэглэгчийг шалгах
  Future<AppUser> _getCustomer() async {
    final user = await _auth.getCurrentUser();

    if (user == null || user.isAdmin) {
      throw Exception('Хэрэглэгчийн эрх шаардлагатай');
    }

    return user;
  }

  Future<List<Cargo>> getMyCargos() async {
    final user = await _getCustomer();

    return _dao.getByUser(user.id);
  }

  Future<Cargo> getCargo(String cargoId) async {
    final user = await _getCustomer();

    final cargo = await _dao.getById(cargoId, user.id);

    if (cargo == null) {
      throw Exception('Ачаа олдсонгүй');
    }

    return cargo;
  }

  Future<void> addCargo({
    required String trackingCode,
    required String description,
  }) async {
    final user = await _getCustomer();

    final error = Validators.trackingCode(trackingCode) ??
        Validators.description(description);

    if (error != null) {
      throw Exception(error);
    }

    try {
      await _dao.insert(
        userId: user.id,
        trackingCode: trackingCode.trim().toUpperCase(),
        description: description.trim(),
      );
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw Exception('Трак код давхардсан байна');
      }
      rethrow;
    }
  }

  Future<void> editCargo({
    required String cargoId,
    required String trackingCode,
    required String description,
  }) async {
    final user = await _getCustomer();

    final error = Validators.trackingCode(trackingCode) ??
        Validators.description(description);

    if (error != null) {
      throw Exception(error);
    }

    try {
      final count = await _dao.update(
        cargoId: cargoId,
        userId: user.id,
        trackingCode: trackingCode.trim().toUpperCase(),
        description: description.trim(),
      );

      if (count == 0) {
        throw Exception('Ачааг засах боломжгүй');
      }
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw Exception('Трак код давхардсан байна');
      }

      rethrow;
    }
  }

  Future<void> deleteCargo(String cargoId) async {
    final user = await _getCustomer();

    final count = await _dao.delete(cargoId, user.id);

    if (count == 0) {
      throw Exception('Ачааг устгах боломжгүй');
    }
  }

  Future<List<CargoHistory>> getHistory(
    String cargoId,
  ) async {
    final user = await _getCustomer();

    await getCargo(cargoId);

    return _dao.getHistory(cargoId, user.id);
  }
}