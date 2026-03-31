class UserProfile {
  final int id;
  final String name;
  final String email;
  final int? age;
  final String role;

  const UserProfile(
      {required this.id,
      required this.name,
      required this.email,
      this.age,
      required this.role});

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: (json['id'] as num).toInt(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      age: (json['age'] as num?)?.toInt(),
      role: (json['role'] ?? 'USER').toString(),
    );
  }
}
