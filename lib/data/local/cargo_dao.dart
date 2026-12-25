import '../../models/cargo.dart';
import '../../models/cargo_history.dart';
import 'app_database.dart';

class CargoDao {
  final _database = AppDatabase.instance;

  // Хэрэглэгчийн бүх ачаа
  Future<List<Cargo>> getByUser(String userId) async {
    final db = await _database.database;

    final rows = await db.query(
      'cargos',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );

    return rows.map(Cargo.fromMap).toList();
  }

  // Нэг ачааны мэдээлэл
  Future<Cargo?> getById(
    String cargoId,
    String userId,
  ) async {
    final db = await _database.database;

    final rows = await db.query(
      'cargos',
      where: 'id = ? AND user_id = ?',
      whereArgs: [cargoId, userId],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    return Cargo.fromMap(rows.first);
  }

  // Ачаа нэмэх
  Future<void> insert({
    required String userId,
    required String trackingCode,
    required String description,
  }) async {
    final db = await _database.database;
    final now = DateTime.now().toIso8601String();

    await db.transaction((txn) async {
      final cargoId = await txn.insert('cargos', {
        'user_id': userId,
        'tracking_code': trackingCode,
        'description': description,
        'status': 0,
        'created_at': now,
      });

      await txn.insert('cargo_history', {
        'cargo_id': cargoId,
        'status': 0,
        'changed_at': now,
      });
    });
  }

  // Ачаа засах
  Future<int> update({
    required String cargoId,
    required String userId,
    required String trackingCode,
    required String description,
  }) async {
    final db = await _database.database;

    return db.update(
      'cargos',
      {
        'tracking_code': trackingCode,
        'description': description,
      },
      where: 'id = ? AND user_id = ? AND status = ?',
      whereArgs: [cargoId, userId, 0],
    );
  }

  // Ачаа устгах
  Future<int> delete(
    String cargoId,
    String userId,
  ) async {
    final db = await _database.database;

    return db.delete(
      'cargos',
      where: 'id = ? AND user_id = ? AND status = ?',
      whereArgs: [cargoId, userId, 0],
    );
  }

  // Ачааны төлөвийн түүх
  Future<List<CargoHistory>> getHistory(
    String cargoId,
    String userId,
  ) async {
    final db = await _database.database;

    final rows = await db.rawQuery('''
      SELECT h.*
      FROM cargo_history h
      JOIN cargos c ON h.cargo_id = c.id
      WHERE h.cargo_id = ? AND c.user_id = ?
      ORDER BY h.status ASC
    ''', [cargoId, userId]);

    return rows.map(CargoHistory.fromMap).toList();
  }
}