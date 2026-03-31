import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medassist_tn/src/config/api_base_url_providers.dart';
import 'package:medassist_tn/src/data/auth/auth_repository_impl.dart';
import 'package:medassist_tn/src/data/local/token_storage.dart';
import 'package:medassist_tn/src/data/remote/api_client.dart';
import 'package:medassist_tn/src/data/remote/auth_api.dart';
import 'package:medassist_tn/src/domain/auth/auth_repository.dart';
import 'package:medassist_tn/src/presentation/auth/auth_controller.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final baseUrl = ref.watch(apiBaseUrlProvider).value ?? 'http://10.0.2.2:8080';
  return ApiClient(baseUrl: baseUrl);
});

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage();
});

final authApiProvider = Provider<AuthApi>((ref) {
  return AuthApi(ref.watch(apiClientProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    api: ref.watch(authApiProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
  );
});

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(ref.watch(authRepositoryProvider));
});

final authTokenProvider = FutureProvider<String?>((ref) {
  return ref.watch(authRepositoryProvider).getToken();
});
