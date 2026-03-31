import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

class ApiClient {
  ApiClient({required this.baseUrl, http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  final String baseUrl;
  final http.Client _httpClient;
  static const Duration _timeout = Duration(seconds: 15);

  Uri _uri(String path) {
    final normalizedBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$normalizedBase$normalizedPath');
  }

  Future<http.Response> postJson(String path, Map<String, dynamic> body,
      {Map<String, String>? headers}) {
    return _httpClient
        .post(
          _uri(path),
          headers: {
            'Content-Type': 'application/json',
            ...?headers,
          },
          body: jsonEncode(body),
        )
        .timeout(_timeout);
  }

  Future<http.Response> putJson(String path, Map<String, dynamic> body,
      {Map<String, String>? headers}) {
    return _httpClient
        .put(
          _uri(path),
          headers: {
            'Content-Type': 'application/json',
            ...?headers,
          },
          body: jsonEncode(body),
        )
        .timeout(_timeout);
  }

  Future<http.Response> delete(String path, {Map<String, String>? headers}) {
    return _httpClient.delete(
      _uri(path),
      headers: {
        'Accept': 'application/json',
        ...?headers,
      },
    ).timeout(_timeout);
  }

  Future<http.Response> getJson(String path, {Map<String, String>? headers}) {
    return _httpClient.get(
      _uri(path),
      headers: {
        'Accept': 'application/json',
        ...?headers,
      },
    ).timeout(_timeout);
  }

  Future<Uint8List> getBytes(String path,
      {Map<String, String>? headers}) async {
    final res = await _httpClient.get(
      _uri(path),
      headers: {
        ...?headers,
      },
    ).timeout(_timeout);

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return res.bodyBytes;
    }

    throw Exception('HTTP ${res.statusCode}');
  }
}
