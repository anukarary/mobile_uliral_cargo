import '../models/admin_cargo.dart';
import '../models/cargo_history.dart';
import '../models/cargo_status.dart';

import 'auth_repository.dart';
import 'firebase/cloud_cargo_repository.dart';
import 'local/cloud_cargo_cache.dart';

class AdminCargoRepository {
  final _auth = AuthRepository();
  final _cloud = CloudCargoRepository();
  final _cache = CloudCargoCache();

  Future<void> _requireAdmin() async {
    final user = await _auth.getCurrentUser();

    if (user == null || !user.isAdmin) {
      throw Exception('Админы эрх шаардлагатай.');
    }
  }

  Future<void> _sync() async {
    final cargos = await _cloud.getCargos();

    await _cache.replaceSnapshot(cargos);
  }

  Future<List<AdminCargo>> getAllCargos() async {
    await _requireAdmin();

    await _sync();

    return _cache.getCargos();
  }

  Future<AdminCargo> getCargo(String cargoId) async {
    await _requireAdmin();

    await _sync();

    final item = await _cache.getCargo(cargoId);

    if (item == null) {
      throw Exception('Ачаа олдсонгүй.');
    }

    return item;
  }

  Future<List<CargoHistory>> getHistory(
    String cargoId,
  ) async {
    await _requireAdmin();

    return _cache.getHistory(cargoId);
  }

  Future<void> weighCargo(
    String cargoId,
    double weight,
  ) async {
    await _requireAdmin();

    await _cloud.weighCargo(cargoId, weight);
  }

  Future<void> advanceStatus(
    String cargoId,
    CargoStatus expectedStatus,
  ) async {
    await _requireAdmin();

    await _cloud.advanceStatus(
      cargoId,
      expectedStatus,
    );
  }
}