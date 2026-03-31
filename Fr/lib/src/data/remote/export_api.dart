import 'package:medassist_tn/src/data/remote/api_client.dart';

class ExportApi {
  ExportApi(this._client);

  final ApiClient _client;

  Future<List<int>> adminStatsPdf({required String token}) async {
    final bytes = await _client.getBytes(
      '/api/admin/exports/stats.pdf',
      headers: {'Authorization': 'Bearer $token'},
    );
    return bytes;
  }

  Future<List<int>> adminStatsExcel({required String token}) async {
    final bytes = await _client.getBytes(
      '/api/admin/exports/stats.xlsx',
      headers: {'Authorization': 'Bearer $token'},
    );
    return bytes;
  }
}
