import 'package:shared_preferences/shared_preferences.dart';

class NotificationPrefs {
  static const _keyPermissionRequested = 'notifications_permission_requested';
  static const _keyEnabled = 'notifications_enabled';

  Future<bool> wasPermissionRequested() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyPermissionRequested) ?? false;
  }

  Future<void> setPermissionRequested(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyPermissionRequested, value);
  }

  Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyEnabled) ?? true;
  }

  Future<void> setEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyEnabled, value);
  }
}
