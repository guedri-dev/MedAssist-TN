import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medassist_tn/src/data/remote/export_api.dart';
import 'package:medassist_tn/src/presentation/auth/auth_providers.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

final exportApiProvider = Provider<ExportApi>((ref) {
  return ExportApi(ref.watch(apiClientProvider));
});

class ExportController extends StateNotifier<AsyncValue<void>> {
  ExportController({required this.exportApi, required this.getToken})
      : super(const AsyncData(null));

  final ExportApi exportApi;
  final Future<String?> Function() getToken;

  Future<String?> exportAdminStatsPdf() async {
    state = const AsyncLoading();
    try {
      final token = await getToken();
      if (token == null || token.isEmpty) {
        state = const AsyncData(null);
        return 'Non authentifié';
      }

      final bytes = await exportApi.adminStatsPdf(token: token);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/medassist_stats.pdf');
      await file.writeAsBytes(bytes, flush: true);
      await OpenFilex.open(file.path);

      state = const AsyncData(null);
      return null;
    } catch (e) {
      state = const AsyncData(null);
      return e.toString();
    }
  }

  Future<String?> exportAdminStatsExcel() async {
    state = const AsyncLoading();
    try {
      final token = await getToken();
      if (token == null || token.isEmpty) {
        state = const AsyncData(null);
        return 'Non authentifié';
      }

      final bytes = await exportApi.adminStatsExcel(token: token);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/medassist_stats.xlsx');
      await file.writeAsBytes(bytes, flush: true);
      await OpenFilex.open(file.path);

      state = const AsyncData(null);
      return null;
    } catch (e) {
      state = const AsyncData(null);
      return e.toString();
    }
  }
}

final exportControllerProvider =
    StateNotifierProvider<ExportController, AsyncValue<void>>((ref) {
  return ExportController(
    exportApi: ref.watch(exportApiProvider),
    getToken: () => ref.read(authRepositoryProvider).getToken(),
  );
});
