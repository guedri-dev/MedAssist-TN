import 'package:medassist_tn/src/domain/models/admin_medication_item.dart';

class AdminUserMedications {
  final int userId;
  final String userName;
  final String userEmail;
  final int? userAge;
  final List<AdminMedicationItem> medications;

  const AdminUserMedications({
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.userAge,
    required this.medications,
  });

  factory AdminUserMedications.fromJson(Map<String, dynamic> json) {
    final meds = (json['medications'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(AdminMedicationItem.fromJson)
        .toList();

    return AdminUserMedications(
      userId: (json['userId'] as num).toInt(),
      userName: (json['userName'] ?? '').toString(),
      userEmail: (json['userEmail'] ?? '').toString(),
      userAge: (json['userAge'] as num?)?.toInt(),
      medications: meds,
    );
  }
}
