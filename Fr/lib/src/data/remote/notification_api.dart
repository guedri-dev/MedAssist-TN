import 'dart:convert';

import 'package:medassist_tn/src/core/result.dart';
import 'package:medassist_tn/src/data/remote/api_client.dart';
import 'package:medassist_tn/src/domain/models/app_notification.dart';

class NotificationApi {
  NotificationApi(this._client);

  final ApiClient _client;

  Future<Result<List<AppNotification>>> list({required String token}) async {
    try {
      final res = await _client.getJson(
        '/api/notifications',
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final json = jsonDecode(res.body);
        if (json is List) {
          return Result.success(
            json
                .whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e))
                .map(AppNotification.fromJson)
                .toList(),
          );
        }
        return Result.failure('Réponse invalide');
      }

      return Result.failure('HTTP ${res.statusCode}');
    } catch (e) {
      return Result.failure('Erreur réseau: $e');
    }
  }

  Future<Result<int>> unreadCount({required String token}) async {
    try {
      final res = await _client.getJson(
        '/api/notifications/unread-count',
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final json = jsonDecode(res.body);
        if (json is Map && json['count'] is num) {
          return Result.success((json['count'] as num).toInt());
        }
        return Result.failure('Réponse invalide');
      }

      return Result.failure('HTTP ${res.statusCode}');
    } catch (e) {
      return Result.failure('Erreur réseau: $e');
    }
  }

  Future<Result<void>> markRead({required String token, required int id}) async {
    try {
      final res = await _client.postJson(
        '/api/notifications/$id/read',
        {},
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode >= 200 && res.statusCode < 300) {
        return Result.success(null);
      }

      return Result.failure('HTTP ${res.statusCode}');
    } catch (e) {
      return Result.failure('Erreur réseau: $e');
    }
  }

  Future<Result<void>> markAllRead({required String token}) async {
    try {
      final res = await _client.postJson(
        '/api/notifications/read-all',
        {},
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode >= 200 && res.statusCode < 300) {
        return Result.success(null);
      }

      return Result.failure('HTTP ${res.statusCode}');
    } catch (e) {
      return Result.failure('Erreur réseau: $e');
    }
  }
}
