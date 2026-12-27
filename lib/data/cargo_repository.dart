import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sqflite/sqflite.dart';

import '../core/app_mode.dart';
import '../core/validators.dart';
import '../models/app_user.dart';
import '../models/cargo.dart';
import '../models/cargo_history.dart';

import 'auth_repository.dart';
import 'firebase/cloud_auth_repository.dart';
import 'firebase/cloud_cargo_repository.dart';
import 'local/cargo_dao.dart';
import 'local/cloud_cargo_cache.dart';

class CargoRepository {
  final _auth = AuthRepository();
  final _local = CargoDao();
  late final _cloudAuth = CloudAuthRepository();
  late final _cloud = CloudCargoRepository();
  final _cache = CloudCargoCache();

  Future<AppUser> _requireCustomer() async {
    final user = await _auth.getCurrentUser();
    if (user == null || user.isAdmin) {
      throw Exception('Хэрэглэгчийн эрх шаардлагатай.');
    }
    return user;
  }

  String _requireUid() {
    final uid = _cloudAuth.currentUid;
    if (uid == null) throw Exception('Firebase-д дахин нэвтэрнэ үү.');
    return uid;
  }

  Future<void> _sync(String uid) async {
    final cargos = await _cloud.getCargos();
    await _cache.replaceSnapshot(cargos, ownerUid: uid);
  }

  Future<List<Cargo>> getMyCargos() async {
    final user = await _requireCustomer();
    if (!AppMode.isFirebase) return _local.getByUser(user.id);
    final uid = _requireUid();
    await _sync(uid);
    final items = await _cache.getCargos(ownerUid: uid);
    return items.map((item) => item.cargo).toList();
  }

  Future<Cargo> getCargo(String cargoId) async {
    final user = await _requireCustomer();
    Cargo? cargo;
    if (!AppMode.isFirebase) {
      cargo = await _local.getById(cargoId, user.id);
    } else {
      final uid = _requireUid();
      await _sync(uid);
      cargo = (await _cache.getCargo(cargoId, ownerUid: uid))?.cargo;
    }
    if (cargo == null) throw Exception('Ачаа олдсонгүй.');
    return cargo;
  }

  Future<List<CargoHistory>> getHistory(String cargoId) async {
    final user = await _requireCustomer();
    if (!AppMode.isFirebase) {
      return _local.getHistory(cargoId, user.id);
    }
    final uid = _requireUid();
    return _cache.getHistory(cargoId, ownerUid: uid);
  }

  void _validate(String trackingCode, String description) {
    final error = Validators.trackingCode(trackingCode) ??
        Validators.description(description);
    if (error != null) throw Exception(error);
  }

  Future<void> addCargo({
    required String trackingCode,
    required String description,
  }) async {
    final user = await _requireCustomer();
    trackingCode = trackingCode.trim().toUpperCase();
    description = description.trim();
    _validate(trackingCode, description);
    try {
      if (!AppMode.isFirebase) {
        await _local.insert(
          userId: user.id,
          trackingCode: trackingCode,
          description: description,
        );
      } else {
        await _cloud.addCargo(
          trackingCode: trackingCode,
          description: description,
        );
      }
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw Exception('Энэ tracking код бүртгэлтэй байна.');
      }
      rethrow;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw Exception('Tracking код давхардсан эсвэл хадгалах эрхгүй.');
      }
      rethrow;
    }
  }

  Future<void> editCargo({
    required String cargoId,
    required String trackingCode,
    required String description,
  }) async {
    final user = await _requireCustomer();
    trackingCode = trackingCode.trim().toUpperCase();
    description = description.trim();
    _validate(trackingCode, description);
    try {
      if (!AppMode.isFirebase) {
        final count = await _local.update(
          cargoId: cargoId,
          userId: user.id,
          trackingCode: trackingCode,
          description: description,
        );
        if (count == 0) throw Exception('Ачааг засах боломжгүй.');
      } else {
        await _cloud.editCargo(
          oldTrackingCode: cargoId,
          trackingCode: trackingCode,
          description: description,
        );
      }
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw Exception('Энэ tracking код бүртгэлтэй байна.');
      }
      rethrow;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw Exception('Tracking код давхардсан эсвэл засах эрхгүй.');
      }
      rethrow;
    }
  }

  Future<void> deleteCargo(String cargoId) async {
    final user = await _requireCustomer();
    if (!AppMode.isFirebase) {
      final count = await _local.delete(cargoId, user.id);
      if (count == 0) throw Exception('Ачааг устгах боломжгүй.');
    } else {
      await _cloud.deleteCargo(cargoId);
    }
  }
}
