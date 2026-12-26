import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/validators.dart';
import '../models/cargo.dart';
import '../models/cargo_history.dart';

import 'auth_repository.dart';
import 'firebase/cloud_auth_repository.dart';
import 'firebase/cloud_cargo_repository.dart';
import 'local/cloud_cargo_cache.dart';

class CargoRepository {
  final _auth = AuthRepository();
  final _cloudAuth = CloudAuthRepository();
  final _cloud = CloudCargoRepository();
  final _cache = CloudCargoCache();

  Future<String> _requireCustomer() async {
    final user = await _auth.getCurrentUser();
    final uid = _cloudAuth.currentUid;

    if (user == null || user.isAdmin || uid == null) {
      throw Exception(
        'Хэрэглэгчийн эрх шаардлагатай.',
      );
    }

    return uid;
  }

  Future<void> _sync(String uid) async {
    final cargos = await _cloud.getCargos();

    await _cache.replaceSnapshot(
      cargos,
      ownerUid: uid,
    );
  }

  Future<List<Cargo>> getMyCargos() async {
    final uid = await _requireCustomer();

    await _sync(uid);

    final items = await _cache.getCargos(
      ownerUid: uid,
    );

    return items.map((item) => item.cargo).toList();
  }

  Future<Cargo> getCargo(String cargoId) async {
    final uid = await _requireCustomer();

    await _sync(uid);

    final item = await _cache.getCargo(
      cargoId,
      ownerUid: uid,
    );

    if (item == null) {
      throw Exception('Ачаа олдсонгүй.');
    }

    return item.cargo;
  }

  Future<List<CargoHistory>> getHistory(
    String cargoId,
  ) async {
    final uid = await _requireCustomer();

    return _cache.getHistory(
      cargoId,
      ownerUid: uid,
    );
  }

  void _validate(
    String trackingCode,
    String description,
  ) {
    final error =
        Validators.trackingCode(trackingCode) ??
        Validators.description(description);

    if (error != null) {
      throw Exception(error);
    }
  }

  Future<void> addCargo({
    required String trackingCode,
    required String description,
  }) async {
    await _requireCustomer();

    trackingCode = trackingCode.trim().toUpperCase();
    description = description.trim();

    _validate(trackingCode, description);

    try {
      await _cloud.addCargo(
        trackingCode: trackingCode,
        description: description,
      );
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw Exception(
          'Tracking код давхардсан эсвэл '
          'хадгалах эрхгүй байна.',
        );
      }

      rethrow;
    }
  }

  Future<void> editCargo({
    required String cargoId,
    required String trackingCode,
    required String description,
  }) async {
    await _requireCustomer();

    trackingCode = trackingCode.trim().toUpperCase();
    description = description.trim();

    _validate(trackingCode, description);

    await _cloud.editCargo(
      oldTrackingCode: cargoId,
      trackingCode: trackingCode,
      description: description,
    );
  }

  Future<void> deleteCargo(String cargoId) async {
    await _requireCustomer();

    await _cloud.deleteCargo(cargoId);
  }
}