import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/tariff.dart';
import '../../core/cargo_rules.dart';
import '../../models/cargo_status.dart';
import 'cloud_auth_repository.dart';

class CloudCargoRepository {
  final _db = FirebaseFirestore.instance;
  final _auth = CloudAuthRepository();

  CollectionReference<Map<String, dynamic>> get _cargos =>
      _db.collection('cargos');

  // Бүх эсвэл өөрийн ачааг унших
  Future<List<Map<String, dynamic>>> getCargos() async {
    final profile = await _auth.getCurrentProfile();

    if (profile == null) {
      throw Exception('Нэвтрэх шаардлагатай.');
    }

    final query = profile['role'] == 'admin'
        ? _cargos
        : _cargos.where(
            'owner_uid',
            isEqualTo: profile['uid'],
          );

    final result = await query.get(
        const GetOptions(source: Source.server),
    );

    return result.docs.map((doc) => doc.data()).toList();
  }

  // Ачаа нэмэх
  Future<void> addCargo({
    required String trackingCode,
    required String description,
  }) async {
    final profile = await _auth.getCurrentProfile();

    if (profile == null || profile['role'] != 'customer') {
      throw Exception('Хэрэглэгчийн эрх шаардлагатай.');
    }

    final code = trackingCode.trim().toUpperCase();
    final ref = _cargos.doc(code);
    final now = Timestamp.now();

    await _db.runTransaction((transaction) async {
      final document = await transaction.get(ref);

      if (document.exists) {
        throw Exception('Энэ tracking код бүртгэлтэй.');
      }

      transaction.set(ref, {
        'owner_uid': profile['uid'],
        'owner_name': profile['name'],
        'owner_phone': profile['phone'],
        'tracking_code': code,
        'description': description.trim(),
        'weight': null,
        'price': null,
        'status': CargoStatus.registered.index,
        'created_at': now,
        'history': {
          's0': now,
        },
      });
    });
  }

  // Ачаа засах
  Future<void> editCargo({
    required String oldTrackingCode,
    required String trackingCode,
    required String description,
  }) async {
    final oldCode = oldTrackingCode.trim().toUpperCase();
    final newCode = trackingCode.trim().toUpperCase();

    final oldRef = _cargos.doc(oldCode);
    final newRef = _cargos.doc(newCode);

    await _db.runTransaction((transaction) async {
      final oldDoc = await transaction.get(oldRef);
      final data = oldDoc.data();

      if (data == null ||
          data['status'] != CargoStatus.registered.index) {
        throw Exception('Ачааг засах боломжгүй.');
      }

      if (oldCode == newCode) {
        transaction.update(oldRef, {
          'description': description.trim(),
        });
      } else {
        final newDoc = await transaction.get(newRef);

        if (newDoc.exists) {
          throw Exception('Энэ tracking код бүртгэлтэй.');
        }

        transaction.set(newRef, {
          ...data,
          'tracking_code': newCode,
          'description': description.trim(),
        });

        transaction.delete(oldRef);
      }
    });
  }

  // Ачаа устгах
  Future<void> deleteCargo(String trackingCode) async {
    await _cargos.doc(trackingCode).delete();
  }

  // Ачаа жинлэх
  Future<void> weighCargo(
    String trackingCode,
    double weight,
  ) async {
    final price = Tariff.calculate(weight);

    await _cargos.doc(trackingCode).update({
      'weight': weight,
      'price': price,
    });
  }

  // Төлөв өөрчлөх
  Future<void> advanceStatus(
    String trackingCode,
    CargoStatus expectedStatus,
  ) async {
    final ref = _cargos.doc(trackingCode);

    await _db.runTransaction((transaction) async {
      final document = await transaction.get(ref);
      final data = document.data();

      if (data == null) {
        throw Exception('Ачаа олдсонгүй.');
      }

      final status = CargoStatus.values[
        data['status'] as int
      ];

      final weight = (data['weight'] as num?)?.toDouble();

      if (status != expectedStatus) {
        throw Exception('Ачааны төлөв өөрчлөгдсөн байна.');
      }

      if (!CargoRules.canAdvance(status, weight) ||
          (status == CargoStatus.warehouse && data['price'] == null)) {
        throw Exception('Төлөв өөрчлөх боломжгүй. Жин, үнийг шалгана уу.');
      }

      final next = CargoRules.nextStatus(status);

      if (next == null) {
        throw Exception('Ачаа аль хэдийн олгогдсон.');
      }

      transaction.update(ref, {
        'status': next.index,
        'history.s${next.index}':
            FieldValue.serverTimestamp(),
      });
    });
  }
}