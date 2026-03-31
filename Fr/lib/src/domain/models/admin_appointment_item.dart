class AdminAppointmentItem {
  final int id;
  final String doctor;
  final String? specialty;
  final String? date;
  final String? time;
  final String location;
  final String? notes;

  const AdminAppointmentItem({
    required this.id,
    required this.doctor,
    required this.specialty,
    required this.date,
    required this.time,
    required this.location,
    required this.notes,
  });

  factory AdminAppointmentItem.fromJson(Map<String, dynamic> json) {
    return AdminAppointmentItem(
      id: (json['id'] as num).toInt(),
      doctor: (json['doctor'] ?? '').toString(),
      specialty: json['specialty']?.toString(),
      date: json['date']?.toString(),
      time: json['time']?.toString(),
      location: (json['location'] ?? '').toString(),
      notes: json['notes']?.toString(),
    );
  }
}
