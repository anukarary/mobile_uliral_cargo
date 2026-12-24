import 'cargo_status.dart';

class Cargo {
  final String id;
  final String userId;
  final String trackingCode;
  final String description;
  final double? weight;
  final int? price;
  final CargoStatus status;
  final DateTime createdAt;

  const Cargo({
    required this.id,
    required this.userId,
    required this.trackingCode,
    required this.description,
    this.weight,
    this.price,
    required this.status,
    required this.createdAt,
  });

  factory Cargo.fromMap(Map<String, dynamic> map) {
    return Cargo(
      id: map['id'].toString(),
      userId: map['user_id'].toString(),
      trackingCode: map['tracking_code'],
      description: map['description'],
      weight: (map['weight'] as num?)?.toDouble(),
      price: map['price'] as int?,
      status: CargoStatus.values[map['status'] as int],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}