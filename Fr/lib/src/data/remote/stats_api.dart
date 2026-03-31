import 'dart:convert';

import 'package:medassist_tn/src/core/result.dart';
import 'package:medassist_tn/src/data/remote/api_client.dart';
import 'package:medassist_tn/src/domain/models/stats.dart';

class StatsApi {
  StatsApi(this._client);

  final ApiClient _client;

  Future<Result<Stats>> me({required String token}) async {
    try {
      final res = await _client.getJson(
        '/api/stats/me',
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        return Result.success(Stats.fromJson(json));
      }

      return Result.failure('HTTP ${res.statusCode}');
    } catch (e) {
      return Result.failure('Erreur réseau: $e');
    }
  }

  Future<Result<Stats>> admin({required String token}) async {
    try {
      final res = await _client.getJson(
        '/api/stats/admin',
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        return Result.success(Stats.fromJson(json));
      }

      return Result.failure('HTTP ${res.statusCode}');
    } catch (e) {
      return Result.failure('Erreur réseau: $e');
    }
  }
}
