import 'package:flutter/foundation.dart';

import '../data/admin_cargo_repository.dart';
import '../models/admin_cargo.dart';
import '../models/cargo_status.dart';
import '../models/cargo_history.dart';

class AdminProvider extends ChangeNotifier {
  final _repository = AdminCargoRepository();

  List<AdminCargo> _cargos = [];

  bool _isLoading = true;
  bool _isSaving = false;
  bool _disposed = false;

  String? _error;
  String? _actionError;

  String _search = '';
  CargoStatus? _filter;

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;

  String? get error => _error;
  String? get actionError => _actionError;

  CargoStatus? get filter => _filter;

  int get totalCount => _cargos.length;

  List<AdminCargo> get cargos =>
      List.unmodifiable(_cargos);

  int countByStatus(CargoStatus status) {
    return _cargos.where((item) {
      return item.cargo.status == status;
    }).length;
  }

  List<AdminCargo> get filteredCargos {
    return _cargos.where((item) {
      final tracking = item.cargo.trackingCode.toLowerCase();
      final phone = item.ownerPhone;
      final name = item.ownerName.toLowerCase();

      final matchesSearch =
          tracking.contains(_search) ||
          phone.contains(_search) ||
          name.contains(_search);

      final matchesStatus =
          _filter == null || item.cargo.status == _filter;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  void setSearch(String value) {
    _search = value.trim().toLowerCase();
    _notify();
  }

  void setFilter(CargoStatus? status) {
    _filter = status;
    _notify();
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
      _cargos = await _repository.getAllCargos();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<bool> _save(
    Future<void> Function() action,
  ) async {
    if (_isSaving) return false;

    _isSaving = true;
    _actionError = null;
    _notify();

    try {
      await action();
      await loadCargos();
      return true;
    } catch (e) {
      _actionError = e.toString().replaceFirst(
        'Exception: ',
        '',
      );

      return false;
    } finally {
      _isSaving = false;
      _notify();
    }
  }

  Future<bool> weighCargo(
    String cargoId,
    double weight,
  ) {
    return _save(
      () => _repository.weighCargo(cargoId, weight),
    );
  }

  Future<bool> advanceStatus(
    String cargoId,
    CargoStatus expectedStatus,
  ) {
    return _save(
      () => _repository.advanceStatus(
        cargoId,
        expectedStatus,
      ),
    );
  }

  Future<({
    AdminCargo item,
    List<CargoHistory> history,
  })> getCargoDetail(String cargoId) async {
    final item = await _repository.getCargo(cargoId);
    final history = await _repository.getHistory(cargoId);

    return (
      item: item,
      history: history,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}