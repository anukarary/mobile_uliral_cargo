import 'package:flutter/foundation.dart';

import '../data/cargo_repository.dart';
import '../models/cargo.dart';
import '../models/cargo_status.dart';
import '../models/cargo_history.dart';

class CargoProvider extends ChangeNotifier {
  final _repository = CargoRepository();

  List<Cargo> _cargos = [];
  bool _isLoading = true;
  bool _isSaving = false;
  bool _disposed = false;

  String? _error;
  String? _actionError;

  List<Cargo> get cargos => List.unmodifiable(_cargos);
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get error => _error;
  String? get actionError => _actionError;

  int get totalPrice {
    return _cargos
        .where((cargo) => cargo.status != CargoStatus.delivered)
        .fold<int>(0, (sum, cargo) => sum + (cargo.price ?? 0));
  }

  int get activeCount {
    return _cargos
        .where((cargo) => cargo.status != CargoStatus.delivered)
        .length;
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<void> loadCargos() async {
    _isLoading = true;
    _error = null;
    _notify();

    try {
      _cargos = await _repository.getMyCargos();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<bool> _save(Future<void> Function() action) async {
    if (_isSaving) return false;

    _isSaving = true;
    _actionError = null;
    _notify();

    try {
      await action();
      await loadCargos();
      return true;
    } catch (e) {
      _actionError = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSaving = false;
      _notify();
    }
  }

  Future<bool> addCargo(
    String trackingCode,
    String description,
  ) {
    return _save(
      () => _repository.addCargo(
        trackingCode: trackingCode,
        description: description,
      ),
    );
  }

  Future<bool> editCargo(
    String cargoId,
    String trackingCode,
    String description,
  ) {
    return _save(
      () => _repository.editCargo(
        cargoId: cargoId,
        trackingCode: trackingCode,
        description: description,
      ),
    );
  }

  Future<bool> deleteCargo(String cargoId) {
    return _save(
      () => _repository.deleteCargo(cargoId),
    );
  }

  Future<({Cargo cargo, List<CargoHistory> history})>
      getCargoDetail(String cargoId) async {
    final cargo = await _repository.getCargo(cargoId);
    final history = await _repository.getHistory(cargoId);

    return (cargo: cargo, history: history);
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}