import 'dart:convert';

import 'package:medassist_tn/src/core/result.dart';
import 'package:medassist_tn/src/data/remote/api_client.dart';

class AuthApi {
  AuthApi(this._client);

  final ApiClient _client;

  Future<Result<String>> login(
      {required String email, required String password}) async {
    try {
      final res = await _client.postJson('/api/auth/login', {
        'email': email,
        'password': password,
      });

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        final token = (json['token'] ?? '').toString();
        if (token.isEmpty) return Result.failure('Token manquant');
        return Result.success(token);
      }

      final backendMessage = _extractMessage(res.body);
      return Result.failure(backendMessage ?? 'HTTP ${res.statusCode}');
    } catch (e) {
      return Result.failure('Erreur réseau: $e');
    }
  }

  Future<Result<void>> forgotPassword({required String email}) async {
    try {
      final res = await _client.postJson('/api/auth/forgot-password', {
        'email': email,
      });

      if (res.statusCode >= 200 && res.statusCode < 300) {
        return Result.success(null);
      }

      final backendMessage = _extractMessage(res.body);
      return Result.failure(backendMessage ?? 'HTTP ${res.statusCode}');
    } catch (e) {
      return Result.failure('Erreur réseau: $e');
    }
  }

  Future<Result<String>> verifyResetCode({
    required String email,
    required String code,
  }) async {
    try {
      final res = await _client.postJson('/api/auth/verify-reset-code', {
        'email': email,
        'code': code,
      });

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        final verificationToken = (json['verificationToken'] ?? '').toString();
        if (verificationToken.isEmpty) {
          return Result.failure('verificationToken manquant');
        }
        return Result.success(verificationToken);
      }

      final backendMessage = _extractMessage(res.body);
      return Result.failure(backendMessage ?? 'HTTP ${res.statusCode}');
    } catch (e) {
      return Result.failure('Erreur réseau: $e');
    }
  }

  Future<Result<void>> resetPassword({
    required String verificationToken,
    required String newPassword,
  }) async {
    try {
      final res = await _client.postJson('/api/auth/reset-password', {
        'verificationToken': verificationToken,
        'newPassword': newPassword,
      });

      if (res.statusCode >= 200 && res.statusCode < 300) {
        return Result.success(null);
      }

      final backendMessage = _extractMessage(res.body);
      return Result.failure(backendMessage ?? 'HTTP ${res.statusCode}');
    } catch (e) {
      return Result.failure('Erreur réseau: $e');
    }
  }

  Future<Result<String>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final res = await _client.postJson('/api/auth/register', {
        'name': name,
        'email': email,
        'password': password,
      });

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        final token = (json['token'] ?? '').toString();
        if (token.isEmpty) return Result.failure('Token manquant');
        return Result.success(token);
      }

      final backendMessage = _extractMessage(res.body);
      return Result.failure(backendMessage ?? 'HTTP ${res.statusCode}');
    } catch (e) {
      return Result.failure('Erreur réseau: $e');
    }
  }

  String? _extractMessage(String body) {
    try {
      final json = jsonDecode(body);
      if (json is Map<String, dynamic>) {
        final msg = json['message'];
        if (msg != null) return msg.toString();
        final err = json['error'];
        if (err != null) return err.toString();
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
