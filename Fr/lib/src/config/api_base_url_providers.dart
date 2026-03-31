import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medassist_tn/src/config/api_base_url_prefs.dart';
import 'package:medassist_tn/src/config/app_config.dart';

final apiBaseUrlPrefsProvider = Provider<ApiBaseUrlPrefs>((ref) {
  return ApiBaseUrlPrefs();
});

final apiBaseUrlProvider = AsyncNotifierProvider<ApiBaseUrlController, String>(
  ApiBaseUrlController.new,
);

class ApiBaseUrlController extends AsyncNotifier<String> {
  @override
  Future<String> build() async {
    final prefs = ref.watch(apiBaseUrlPrefsProvider);
    final saved = await prefs.getBaseUrl();
    return saved ?? AppConfig.apiBaseUrl;
  }

  Future<void> setBaseUrl(String baseUrl) async {
    final normalized = baseUrl.trim();
    await ref.read(apiBaseUrlPrefsProvider).setBaseUrl(normalized);
    state = AsyncData(normalized);
  }

  Future<void> resetToDefault() async {
    await ref.read(apiBaseUrlPrefsProvider).clear();
    state = const AsyncData(AppConfig.apiBaseUrl);
  }
}
