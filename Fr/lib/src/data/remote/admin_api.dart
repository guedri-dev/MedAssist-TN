import 'dart:convert';

import 'package:medassist_tn/src/core/result.dart';
import 'package:medassist_tn/src/data/remote/api_client.dart';
import 'package:medassist_tn/src/domain/models/admin_user_appointments.dart';
import 'package:medassist_tn/src/domain/models/admin_user.dart';
import 'package:medassist_tn/src/domain/models/admin_user_medications.dart';

class AdminApi {
  AdminApi(this._client);

  final ApiClient _client;

  Future<Result<List<AdminUser>>> listUsers({required String token}) async {
    try {
      final res = await _client.getJson(
        '/api/admin/users',
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final list = jsonDecode(res.body) as List<dynamic>;
        final users = list
            .map((e) => AdminUser.fromJson(e as Map<String, dynamic>))
            .toList();
        return Result.success(users);
      }

      return Result.failure('HTTP ${res.statusCode}');
    } catch (e) {
      return Result.failure('Erreur réseau: $e');
    }
  }

  Future<Result<AdminUser>> updateUserRole({
    required String token,
    required int userId,
    required String role,
  }) async {
    try {
      final res = await _client.putJson(
        '/api/admin/users/$userId/role',
        {'role': role},
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        return Result.success(AdminUser.fromJson(json));
      }

      return Result.failure('HTTP ${res.statusCode}');
    } catch (e) {
      return Result.failure('Erreur réseau: $e');
    }
  }

  Future<Result<AdminUser>> updateUser({
    required String token,
    required int userId,
    required String name,
    required String email,
    int? age,
  }) async {
    try {
      final res = await _client.putJson(
        '/api/admin/users/$userId',
        {
          'name': name,
          'email': email,
          'age': age,
        },
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        return Result.success(AdminUser.fromJson(json));
      }

      return Result.failure('HTTP ${res.statusCode}');
    } catch (e) {
      return Result.failure('Erreur réseau: $e');
    }
  }

  Future<Result<void>> deleteUser({
    required String token,
    required int userId,
  }) async {
    try {
      final res = await _client.delete(
        '/api/admin/users/$userId',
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

  Future<Result<List<AdminUserMedications>>> listAllMedications({
    required String token,
  }) async {
    try {
      final res = await _client.getJson(
        '/api/admin/data/medications',
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final json = jsonDecode(res.body) as List<dynamic>;
        final items = json
            .whereType<Map<String, dynamic>>()
            .map(AdminUserMedications.fromJson)
            .toList();
        return Result.success(items);
      }

      return Result.failure('HTTP ${res.statusCode}');
    } catch (e) {
      return Result.failure('Erreur réseau: $e');
    }
  }

  Future<Result<List<AdminUserAppointments>>> listAllAppointments({
    required String token,
  }) async {
    try {
      final res = await _client.getJson(
        '/api/admin/data/appointments',
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final json = jsonDecode(res.body) as List<dynamic>;
        final items = json
            .whereType<Map<String, dynamic>>()
            .map(AdminUserAppointments.fromJson)
            .toList();
        return Result.success(items);
      }

      return Result.failure('HTTP ${res.statusCode}');
    } catch (e) {
      return Result.failure('Erreur réseau: $e');
    }
  }
}
