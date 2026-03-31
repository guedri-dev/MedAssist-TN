class AdminUser {
  final int id;
  final String name;
  final String email;
  final int? age;
  final String role;

  const AdminUser({
    required this.id,
    required this.name,
    required this.email,
    required this.age,
    required this.role,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      id: (json['id'] as num).toInt(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      age: (json['age'] as num?)?.toInt(),
      role: (json['role'] ?? 'USER').toString(),
    );
  }
}
