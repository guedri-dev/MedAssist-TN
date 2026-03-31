class Medication {
  final String id;
  final String name;
  final String dose;
  final String time; // HH:mm
  final String frequency;

  const Medication({
    required this.id,
    required this.name,
    required this.dose,
    required this.time,
    required this.frequency,
  });

  factory Medication.fromJson(Map<String, dynamic> json) {
    final rawTime = (json['time'] ?? '').toString();
    final normalizedTime =
        rawTime.length >= 5 ? rawTime.substring(0, 5) : rawTime;

    return Medication(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      dose: (json['dose'] ?? '').toString(),
      time: normalizedTime,
      frequency: (json['frequency'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'dose': dose,
      'time': time,
      'frequency': frequency,
    };
  }
}
