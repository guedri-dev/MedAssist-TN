import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'notification_providers.dart';

class NotificationBootstrap {
  static Future<void> ensureInitialized(WidgetRef ref) async {
    await ref.read(notificationServiceProvider).init();
  }

  static Future<void> requestPermissionFirstLaunch(WidgetRef ref) async {
    await ref.read(notificationServiceProvider).requestPermissionIfNeeded();
    ref.invalidate(notificationPermissionProvider);
  }
}
