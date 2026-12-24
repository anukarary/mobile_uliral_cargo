enum UserRole { customer, admin }

class AppUser {
  final String id;
  final String name;
  final String phone;
  final UserRole role;

  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
  });

  bool get isAdmin => role == UserRole.admin;

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id'].toString(),
      name: map['name'],
      phone: map['phone'],
      role: UserRole.values.byName(map['role']),
    );
  }
}