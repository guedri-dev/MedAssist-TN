class AdminMedicationItem {
  final int id;
  final String name;
  final String dose;
  final String? time;
  final String frequency;

  const AdminMedicationItem({
    required this.id,
    required this.name,
    required this.dose,
    required this.time,
    required this.frequency,
  });

  factory AdminMedicationItem.fromJson(Map<String, dynamic> json) {
    return AdminMedicationItem(
      id: (json['id'] as num).toInt(),
      name: (json['name'] ?? '').toString(),
      dose: (json['dose'] ?? '').toString(),
      time: json['time']?.toString(),
      frequency: (json['frequency'] ?? '').toString(),
    );
  }
}
