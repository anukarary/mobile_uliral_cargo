import '../../core/tariff.dart';
import '../../core/cargo_rules.dart';
import '../../models/admin_cargo.dart';
import '../../models/cargo.dart';
import '../../models/cargo_status.dart';
import '../../models/cargo_history.dart';
import 'app_database.dart';

class AdminCargoDao {
  final _database = AppDatabase.instance;

  // Бүх хэрэглэгчийн ачааг авах
  Future<List<AdminCargo>> getAllCargos() async {
    final db = await _database.database;

    final rows = await db.rawQuery('''
      SELECT 
        c.*,
        u.name AS owner_name,
        u.phone AS owner_phone
      FROM cargos c
      INNER JOIN users u ON c.user_id = u.id
      ORDER BY c.created_at DESC
    ''');

    return rows.map(AdminCargo.fromMap).toList();
  }

  // Нэг ачааны мэдээлэл авах
  Future<AdminCargo?> getCargo(String cargoId) async {
    final db = await _database.database;

    final rows = await db.rawQuery('''
      SELECT
        c.*,
        u.name AS owner_name,
        u.phone AS owner_phone
      FROM cargos c
      INNER JOIN users u ON c.user_id = u.id
      WHERE c.id = ?
    ''', [cargoId]);

    if (rows.isEmpty) return null;

    return AdminCargo.fromMap(rows.first);
  }

  // Ачааны төлөвийн түүх
  Future<List<CargoHistory>> getHistory(
    String cargoId,
  ) async {
    final db = await _database.database;

    final rows = await db.query(
      'cargo_history',
      where: 'cargo_id = ?',
      whereArgs: [cargoId],
      orderBy: 'status ASC',
    );

    return rows.map(CargoHistory.fromMap).toList();
  }

  // Ачаа жинлэх, үнэ тооцоолох
  Future<void> weighCargo(
    String cargoId,
    double weight,
  ) async {
    if (!Tariff.isValidWeight(weight)) {
      throw Exception('Ачааны жин буруу байна.');
    }

    final db = await _database.database;
    final price = Tariff.calculate(weight);

    final count = await db.update(
      'cargos',
      {
        'weight': weight,
        'price': price,
      },
      where: 'id = ? AND status = ?',
      whereArgs: [
        cargoId,
        CargoStatus.warehouse.index,
      ],
    );

    if (count == 0) {
      throw Exception(
        'Зөвхөн агуулахад байгаа ачааг жинлэнэ.',
      );
    }
  }

  // Ачааны төлөвийг нэг алхмаар урагшлуулах
  Future<void> advanceStatus(
    String cargoId,
    CargoStatus expectedStatus,
  ) async {
    final db = await _database.database;

    await db.transaction((txn) async {
      final rows = await txn.query(
        'cargos',
        where: 'id = ?',
        whereArgs: [cargoId],
      );

      if (rows.isEmpty) {
        throw Exception('Ачаа олдсонгүй.');
      }

      final cargo = Cargo.fromMap(rows.first);

      if (cargo.status != expectedStatus) {
        throw Exception(
          'Төлөв өөрчлөгдсөн байна. Дахин шинэчилнэ үү.',
        );
      }

      if (!CargoRules.canAdvance(
        cargo.status,
        cargo.weight,
      )) {
        throw Exception(
          'Ачааны төлөвийг өөрчлөх боломжгүй.',
        );
      }

      if (cargo.status == CargoStatus.warehouse &&
          cargo.price == null) {
        throw Exception('Эхлээд ачааг жинлэнэ үү.');
      }

      final next = CargoRules.nextStatus(cargo.status);

      if (next == null) {
        throw Exception('Ачаа аль хэдийн олгогдсон.');
      }

      final now = DateTime.now().toIso8601String();

      await txn.update(
        'cargos',
        {
          'status': next.index,
        },
        where: 'id = ?',
        whereArgs: [cargoId],
      );

      await txn.insert(
        'cargo_history',
        {
          'cargo_id': cargoId,
          'status': next.index,
          'changed_at': now,
        },
      );
    });
  }
}