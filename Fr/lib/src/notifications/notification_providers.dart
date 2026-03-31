import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'notification_prefs.dart';
import 'notification_service.dart';

final notificationPrefsProvider = Provider<NotificationPrefs>((ref) {
  return NotificationPrefs();
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(ref.read(notificationPrefsProvider));
});

final notificationPermissionProvider =
    FutureProvider<NotificationPermissionState>((ref) async {
  return ref.read(notificationServiceProvider).getPermissionState();
});

final notificationEnabledProvider = FutureProvider<bool>((ref) async {
  return ref.read(notificationServiceProvider).isUserEnabled();
});

final exactAlarmsAllowedProvider = FutureProvider<bool>((ref) async {
  return ref.read(notificationServiceProvider).canScheduleExactAlarms();
});
