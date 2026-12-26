import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sqflite/sqflite.dart';

import '../../models/admin_cargo.dart';
import '../../models/cargo_history.dart';
import 'app_database.dart';

class CloudCargoCache {
  Future<Database> _prepare() async {
    final db = await AppDatabase.instance.database;

    await db.execute('''
      CREATE TABLE IF NOT EXISTS cloud_cargos (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        owner_name TEXT NOT NULL,
        owner_phone TEXT NOT NULL,
        tracking_code TEXT NOT NULL UNIQUE,
        description TEXT NOT NULL,
        weight REAL,
        price INTEGER,
        status INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS cloud_cargo_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cargo_id TEXT NOT NULL,
        status INTEGER NOT NULL,
        changed_at TEXT NOT NULL,
        FOREIGN KEY (cargo_id)
          REFERENCES cloud_cargos(id)
          ON DELETE CASCADE,
        UNIQUE(cargo_id, status)
      )
    ''');

    return db;
  }

  Future<void> replaceSnapshot(
    List<Map<String, dynamic>> cargos, {
    String? ownerUid,
  }) async {
    final db = await _prepare();

    await db.transaction((txn) async {
      await txn.delete(
        'cloud_cargos',
        where: ownerUid == null ? null : 'user_id = ?',
        whereArgs: ownerUid == null ? null : [ownerUid],
      );

      for (final data in cargos) {
        final code = data['tracking_code'] as String;

        if (ownerUid != null &&
            data['owner_uid'] != ownerUid) {
          throw Exception('Ачааны эзэмшигч тохирохгүй.');
        }

        await txn.insert(
          'cloud_cargos',
          {
            'id': code,
            'user_id': data['owner_uid'],
            'tracking_code': code,
            'owner_name': data['owner_name'],
            'owner_phone': data['owner_phone'],
            'description': data['description'],
            'weight': data['weight'],
            'price': data['price'],
            'status': data['status'],
            'created_at': (data['created_at'] as Timestamp)
                .toDate()
                .toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        final history = Map<String, dynamic>.from(
          data['history'] as Map,
        );

        for (final entry in history.entries) {
          final status = int.parse(
            entry.key.substring(1),
          );

          final changedAt = (entry.value as Timestamp)
              .toDate()
              .toIso8601String();

          await txn.insert(
            'cloud_cargo_history',
            {
              'cargo_id': code,
              'status': status,
              'changed_at': changedAt,
            },
          );
        }
      }
    });
  }

  Future<List<AdminCargo>> getCargos({
    String? ownerUid,
  }) async {
    final db = await _prepare();

    final rows = await db.query(
      'cloud_cargos',
      where: ownerUid == null ? null : 'user_id = ?',
      whereArgs: ownerUid == null ? null : [ownerUid],
      orderBy: 'created_at DESC',
    );

    return rows.map(AdminCargo.fromMap).toList();
  }

  Future<AdminCargo?> getCargo(
    String cargoId, {
    String? ownerUid,
  }) async {
    final db = await _prepare();

    final rows = await db.query(
      'cloud_cargos',
      where: ownerUid == null
          ? 'id = ?'
          : 'id = ? AND user_id = ?',
      whereArgs: ownerUid == null
          ? [cargoId]
          : [cargoId, ownerUid],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    return AdminCargo.fromMap(rows.first);
  }

  Future<List<CargoHistory>> getHistory(
    String cargoId, {
    String? ownerUid,
  }) async {
    final db = await _prepare();

    final rows = await db.rawQuery(
      '''
        SELECT h.*
        FROM cloud_cargo_history h
        INNER JOIN cloud_cargos c
          ON h.cargo_id = c.id
        WHERE c.id = ?
        ${ownerUid == null ? '' : 'AND c.user_id = ?'}
        ORDER BY h.status ASC
      ''',
      ownerUid == null
          ? [cargoId]
          : [cargoId, ownerUid],
    );

    return rows.map(CargoHistory.fromMap).toList();
  }
}