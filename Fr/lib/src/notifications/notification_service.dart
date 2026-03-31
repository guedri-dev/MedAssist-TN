import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'notification_prefs.dart';

enum NotificationPermissionState {
  granted,
  denied,
  permanentlyDenied,
  restricted,
  notSupported,
}

class NotificationService {
  NotificationService(this._prefs);

  final NotificationPrefs _prefs;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (kIsWeb) {
      return;
    }

    tz.initializeTimeZones();

    final String localTz = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(localTz));

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(initSettings);

    const androidChannel = AndroidNotificationChannel(
      'medassist_reminders',
      'Rappels MedAssist',
      description: 'Rappels médicaments et rendez-vous',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
      showBadge: true,
    );

    final androidSpecific = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidSpecific?.createNotificationChannel(androidChannel);

    _initialized = true;
  }

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await init();
  }

  Future<bool> canScheduleExactAlarms() async {
    if (kIsWeb) return false;
    await _ensureInitialized();
    final androidSpecific = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final can = await androidSpecific?.canScheduleExactNotifications();
    return can ?? false;
  }

  Future<void> requestExactAlarmsPermission() async {
    if (kIsWeb) return;
    await _ensureInitialized();
    final androidSpecific = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidSpecific?.requestExactAlarmsPermission();
  }

  Future<NotificationPermissionState> getPermissionState() async {
    if (kIsWeb) {
      return NotificationPermissionState.notSupported;
    }

    final status = await Permission.notification.status;
    if (status.isGranted) return NotificationPermissionState.granted;
    if (status.isPermanentlyDenied) {
      return NotificationPermissionState.permanentlyDenied;
    }
    if (status.isRestricted) return NotificationPermissionState.restricted;
    if (status.isDenied) return NotificationPermissionState.denied;
    return NotificationPermissionState.denied;
  }

  Future<bool> requestPermissionIfNeeded() async {
    if (kIsWeb) return false;

    final alreadyAsked = await _prefs.wasPermissionRequested();
    if (alreadyAsked) {
      final st = await getPermissionState();
      return st == NotificationPermissionState.granted;
    }

    await _prefs.setPermissionRequested(true);

    final res = await Permission.notification.request();
    return res.isGranted;
  }

  Future<void> openSystemSettings() async {
    await openAppSettings();
  }

  Future<bool> isUserEnabled() => _prefs.isEnabled();

  Future<void> setUserEnabled(bool enabled) async {
    await _prefs.setEnabled(enabled);
    if (!enabled) {
      await _plugin.cancelAll();
    }
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  Future<void> showTestNotification() async {
    debugPrint('[NotificationService] showTestNotification()');
    await _ensureInitialized();
    final enabled = await _prefs.isEnabled();
    debugPrint('[NotificationService] enabled=$enabled');
    if (!enabled) {
      debugPrint('[NotificationService] Skipped: user disabled notifications');
      return;
    }

    final perm = await getPermissionState();
    debugPrint('[NotificationService] permission=$perm');
    if (perm != NotificationPermissionState.granted) {
      debugPrint('[NotificationService] Skipped: permission not granted');
      return;
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'medassist_reminders',
        'Rappels MedAssist',
        channelDescription: 'Rappels médicaments et rendez-vous',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _plugin.show(
      999999,
      'Notification test',
      'Si tu vois ceci, les notifications fonctionnent.',
      details,
    );
    debugPrint('[NotificationService] showTestNotification() -> sent');
    final pending = await _plugin.pendingNotificationRequests();
    debugPrint(
        '[NotificationService] pendingNotificationRequests=${pending.length}');
  }

  Future<void> scheduleTestNotification(
      {Duration delay = const Duration(seconds: 10)}) async {
    debugPrint(
        '[NotificationService] scheduleTestNotification(delay=${delay.inSeconds}s)');
    await _ensureInitialized();
    final enabled = await _prefs.isEnabled();
    debugPrint('[NotificationService] enabled=$enabled');
    if (!enabled) {
      debugPrint('[NotificationService] Skipped: user disabled notifications');
      return;
    }

    final perm = await getPermissionState();
    debugPrint('[NotificationService] permission=$perm');
    if (perm != NotificationPermissionState.granted) {
      debugPrint('[NotificationService] Skipped: permission not granted');
      return;
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'medassist_reminders',
        'Rappels MedAssist',
        channelDescription: 'Rappels médicaments et rendez-vous',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    final scheduled = tz.TZDateTime.now(tz.local).add(delay);
    final useExact = await canScheduleExactAlarms();
    debugPrint(
        '[NotificationService] exactAlarmsAllowed=$useExact scheduled=$scheduled tz=${tz.local.name}');
    await _plugin.zonedSchedule(
      999998,
      'Notification programmée (test)',
      'Elle doit apparaître dans ~${delay.inSeconds}s.',
      scheduled,
      details,
      androidScheduleMode: useExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
    debugPrint('[NotificationService] scheduleTestNotification() -> scheduled');
    final pending = await _plugin.pendingNotificationRequests();
    debugPrint(
        '[NotificationService] pendingNotificationRequests=${pending.length}');
  }

  Future<void> scheduleMedicationDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    debugPrint(
        '[NotificationService] scheduleMedicationDaily(id=$id hour=$hour minute=$minute)');
    await _ensureInitialized();
    final enabled = await _prefs.isEnabled();
    debugPrint('[NotificationService] enabled=$enabled');
    if (!enabled) {
      debugPrint('[NotificationService] Skipped: user disabled notifications');
      return;
    }

    final perm = await getPermissionState();
    debugPrint('[NotificationService] permission=$perm');
    if (perm != NotificationPermissionState.granted) {
      debugPrint('[NotificationService] Skipped: permission not granted');
      return;
    }

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'medassist_reminders',
        'Rappels MedAssist',
        channelDescription: 'Rappels médicaments et rendez-vous',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    final useExact = await canScheduleExactAlarms();
    debugPrint(
        '[NotificationService] exactAlarmsAllowed=$useExact scheduled=$scheduled tz=${tz.local.name}');
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduled,
      details,
      androidScheduleMode: useExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
    debugPrint('[NotificationService] scheduleMedicationDaily() -> scheduled');
    final pending = await _plugin.pendingNotificationRequests();
    debugPrint(
        '[NotificationService] pendingNotificationRequests=${pending.length}');
  }
}
