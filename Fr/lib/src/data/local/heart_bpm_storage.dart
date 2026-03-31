import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class HeartBpmMeasurement {
  const HeartBpmMeasurement({required this.bpm, required this.measuredAt});

  final int bpm;
  final DateTime measuredAt;

  Map<String, dynamic> toJson() => {
        'bpm': bpm,
        'measuredAt': measuredAt.toIso8601String(),
      };

  factory HeartBpmMeasurement.fromJson(Map<String, dynamic> json) {
    return HeartBpmMeasurement(
      bpm: (json['bpm'] as num).toInt(),
      measuredAt: DateTime.tryParse((json['measuredAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}

class HeartBpmStorage {
  static const _key = 'heart_bpm_measurements_v1';

  Future<List<HeartBpmMeasurement>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .map(HeartBpmMeasurement.fromJson)
          .toList()
        ..sort((a, b) => b.measuredAt.compareTo(a.measuredAt));
    } catch (_) {
      return [];
    }
  }

  Future<void> add(HeartBpmMeasurement measurement, {int maxItems = 30}) async {
    final list = await load();
    final updated = [measurement, ...list];
    final trimmed = updated.take(maxItems).toList();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(trimmed.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
