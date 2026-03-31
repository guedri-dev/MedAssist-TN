import 'dart:convert';

import 'package:medassist_tn/src/core/result.dart';
import 'package:medassist_tn/src/data/remote/api_client.dart';
import 'package:medassist_tn/src/domain/models/user_profile.dart';

class UserApi {
  UserApi(this._client);

  final ApiClient _client;

  Future<Result<UserProfile>> me({required String token}) async {
    try {
      final res = await _client.getJson(
        '/api/users/me',
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        return Result.success(UserProfile.fromJson(json));
      }

      return Result.failure('HTTP ${res.statusCode}');
    } catch (e) {
      return Result.failure('Erreur réseau: $e');
    }
  }

  Future<Result<UserProfile>> updateMe({
    required String token,
    required String name,
    required String email,
    int? age,
  }) async {
    try {
      final res = await _client.putJson(
        '/api/users/me',
        {
          'name': name,
          'email': email,
          'age': age,
        },
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        return Result.success(UserProfile.fromJson(json));
      }

      return Result.failure('HTTP ${res.statusCode}');
    } catch (e) {
      return Result.failure('Erreur réseau: $e');
    }
  }
}
