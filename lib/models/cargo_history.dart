import 'cargo_status.dart';

class CargoHistory {
  final String id;
  final String cargoId;
  final CargoStatus status;
  final DateTime changedAt;

  const CargoHistory({
    required this.id,
    required this.cargoId,
    required this.status,
    required this.changedAt,
  });

  factory CargoHistory.fromMap(Map<String, dynamic> map) {
    return CargoHistory(
      id: map['id'].toString(),
      cargoId: map['cargo_id'].toString(),
      status: CargoStatus.values[map['status'] as int],
      changedAt: DateTime.parse(map['changed_at']),
    );
  }
}