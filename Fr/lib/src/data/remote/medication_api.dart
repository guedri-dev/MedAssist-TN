import 'dart:convert';

import 'package:medassist_tn/src/core/result.dart';
import 'package:medassist_tn/src/data/remote/api_client.dart';
import 'package:medassist_tn/src/domain/models/medication.dart';

class MedicationApi {
  MedicationApi(this._client);

  final ApiClient _client;

  Future<Result<List<Medication>>> list({required String token}) async {
    try {
      final res = await _client.getJson(
        '/api/medications',
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final json = jsonDecode(res.body);
        if (json is List) {
          return Result.success(
            json
                .whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e))
                .map(Medication.fromJson)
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

  Future<Result<Medication>> create(
      {required String token, required Map<String, dynamic> payload}) async {
    try {
      final res = await _client.postJson(
        '/api/medications',
        payload,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        return Result.success(Medication.fromJson(json));
      }

      return Result.failure('HTTP ${res.statusCode}');
    } catch (e) {
      return Result.failure('Erreur réseau: $e');
    }
  }

  Future<Result<Medication>> update({
    required String token,
    required String id,
    required Map<String, dynamic> payload,
  }) async {
    try {
      final res = await _client.putJson(
        '/api/medications/$id',
        payload,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        return Result.success(Medication.fromJson(json));
      }

      return Result.failure('HTTP ${res.statusCode}');
    } catch (e) {
      return Result.failure('Erreur réseau: $e');
    }
  }

  Future<Result<void>> deleteById(
      {required String token, required String id}) async {
    try {
      final res = await _client.delete(
        '/api/medications/$id',
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode == 204 ||
          (res.statusCode >= 200 && res.statusCode < 300)) {
        return Result.success(null);
      }

      return Result.failure('HTTP ${res.statusCode}');
    } catch (e) {
      return Result.failure('Erreur réseau: $e');
    }
  }
}
