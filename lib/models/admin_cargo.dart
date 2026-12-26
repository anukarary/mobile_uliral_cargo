import 'cargo.dart';

class AdminCargo {
  final Cargo cargo;
  final String ownerName;
  final String ownerPhone;

  const AdminCargo({
    required this.cargo,
    required this.ownerName,
    required this.ownerPhone,
  });

  factory AdminCargo.fromMap(Map<String, dynamic> map) {
    return AdminCargo(
      cargo: Cargo.fromMap(map),
      ownerName: map['owner_name'] as String,
      ownerPhone: map['owner_phone'] as String,
    );
  }
}