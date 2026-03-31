class Appointment {
  final String id;
  final String date; // ISO yyyy-MM-dd
  final String time; // HH:mm
  final String doctor;
  final String specialty;
  final String location;
  final String? notes;

  const Appointment({
    required this.id,
    required this.date,
    required this.time,
    required this.doctor,
    required this.specialty,
    required this.location,
    this.notes,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    final rawTime = (json['time'] ?? '').toString();
    final normalizedTime =
        rawTime.length >= 5 ? rawTime.substring(0, 5) : rawTime;
    final rawDate = (json['date'] ?? '').toString();
    final normalizedDate =
        rawDate.length >= 10 ? rawDate.substring(0, 10) : rawDate;

    return Appointment(
      id: (json['id'] ?? '').toString(),
      date: normalizedDate,
      time: normalizedTime,
      doctor: (json['doctor'] ?? '').toString(),
      specialty:
          (json['specialty'] == null) ? '' : json['specialty'].toString(),
      location: (json['location'] ?? '').toString(),
      notes: json['notes']?.toString(),
    );
  }

  String get doctorName => doctor;

  Map<String, dynamic> toJson() {
    return {
      'doctor': doctor,
      'specialty': specialty,
      'date': date,
      'time': time,
      'location': location,
      'notes': notes,
    };
  }
}
