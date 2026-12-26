import '../models/admin_cargo.dart';
import '../models/cargo_history.dart';
import '../models/cargo_status.dart';
import 'auth_repository.dart';
import 'local/admin_cargo_dao.dart';

class AdminCargoRepository {
  final _dao = AdminCargoDao();
  final _auth = AuthRepository();

  // Админы эрхийг шалгах
  Future<void> _requireAdmin() async {
    final user = await _auth.getCurrentUser();

    if (user == null || !user.isAdmin) {
      throw Exception('Админы эрх шаардлагатай.');
    }
  }

  Future<List<AdminCargo>> getAllCargos() async {
    await _requireAdmin();

    return _dao.getAllCargos();
  }

  Future<AdminCargo> getCargo(String cargoId) async {
    await _requireAdmin();

    final cargo = await _dao.getCargo(cargoId);

    if (cargo == null) {
      throw Exception('Ачаа олдсонгүй.');
    }

    return cargo;
  }

  Future<List<CargoHistory>> getHistory(
    String cargoId,
  ) async {
    await _requireAdmin();

    return _dao.getHistory(cargoId);
  }

  Future<void> weighCargo(
    String cargoId,
    double weight,
  ) async {
    await _requireAdmin();

    await _dao.weighCargo(cargoId, weight);
  }

  Future<void> advanceStatus(
    String cargoId,
    CargoStatus expectedStatus,
  ) async {
    await _requireAdmin();

    await _dao.advanceStatus(
      cargoId,
      expectedStatus,
    );
  }
}