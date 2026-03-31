import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medassist_tn/src/data/remote/appointment_api.dart';
import 'package:medassist_tn/src/data/remote/medication_api.dart';
import 'package:medassist_tn/src/data/remote/notification_api.dart';
import 'package:medassist_tn/src/data/remote/user_api.dart';
import 'package:medassist_tn/src/domain/models/appointment.dart';
import 'package:medassist_tn/src/domain/models/medication.dart';
import 'package:medassist_tn/src/domain/models/app_notification.dart';
import 'package:medassist_tn/src/domain/models/user_profile.dart';
import 'package:medassist_tn/src/presentation/auth/auth_providers.dart';

final userApiProvider = Provider<UserApi>((ref) {
  return UserApi(ref.watch(apiClientProvider));
});

final medicationApiProvider = Provider<MedicationApi>((ref) {
  return MedicationApi(ref.watch(apiClientProvider));
});

final appointmentApiProvider = Provider<AppointmentApi>((ref) {
  return AppointmentApi(ref.watch(apiClientProvider));
});

final notificationApiProvider = Provider<NotificationApi>((ref) {
  return NotificationApi(ref.watch(apiClientProvider));
});

final medicationsProvider = FutureProvider<List<Medication>>((ref) async {
  final token = await ref.watch(authRepositoryProvider).getToken();
  if (token == null || token.isEmpty) return [];

  final res = await ref.watch(medicationApiProvider).list(token: token);
  if (res.isSuccess) return res.data ?? [];
  return [];
});

final appointmentsProvider = FutureProvider<List<Appointment>>((ref) async {
  final token = await ref.watch(authRepositoryProvider).getToken();
  if (token == null || token.isEmpty) return [];

  final res = await ref.watch(appointmentApiProvider).list(token: token);
  if (res.isSuccess) return res.data ?? [];
  return [];
});

final userProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final token = await ref.watch(authRepositoryProvider).getToken();
  if (token == null || token.isEmpty) return null;

  final res = await ref.watch(userApiProvider).me(token: token);
  if (res.isSuccess) return res.data;
  return null;
});

final notificationsProvider =
    FutureProvider<List<AppNotification>>((ref) async {
  final token = await ref.watch(authRepositoryProvider).getToken();
  if (token == null || token.isEmpty) return [];

  final res = await ref.watch(notificationApiProvider).list(token: token);
  if (res.isSuccess) return res.data ?? [];
  return [];
});

final unreadNotificationsCountProvider = FutureProvider<int>((ref) async {
  final token = await ref.watch(authRepositoryProvider).getToken();
  if (token == null || token.isEmpty) return 0;

  final res =
      await ref.watch(notificationApiProvider).unreadCount(token: token);
  if (res.isSuccess) return res.data ?? 0;
  return 0;
});
