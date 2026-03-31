import 'package:medassist_tn/src/domain/models/admin_appointment_item.dart';

class AdminUserAppointments {
  final int userId;
  final String userName;
  final String userEmail;
  final int? userAge;
  final List<AdminAppointmentItem> appointments;

  const AdminUserAppointments({
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.userAge,
    required this.appointments,
  });

  factory AdminUserAppointments.fromJson(Map<String, dynamic> json) {
    final appts = (json['appointments'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(AdminAppointmentItem.fromJson)
        .toList();

    return AdminUserAppointments(
      userId: (json['userId'] as num).toInt(),
      userName: (json['userName'] ?? '').toString(),
      userEmail: (json['userEmail'] ?? '').toString(),
      userAge: (json['userAge'] as num?)?.toInt(),
      appointments: appts,
    );
  }
}
