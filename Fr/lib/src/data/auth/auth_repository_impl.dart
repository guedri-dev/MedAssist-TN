import 'package:medassist_tn/src/core/result.dart';
import 'package:medassist_tn/src/data/local/token_storage.dart';
import 'package:medassist_tn/src/data/remote/auth_api.dart';
import 'package:medassist_tn/src/domain/auth/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required AuthApi api, required TokenStorage tokenStorage})
      : _api = api,
        _tokenStorage = tokenStorage;

  final AuthApi _api;
  final TokenStorage _tokenStorage;

  @override
  Future<Result<void>> login({required String email, required String password}) async {
    final res = await _api.login(email: email, password: password);
    if (!res.isSuccess) return Result.failure(res.error ?? 'Erreur');
    await _tokenStorage.saveToken(res.data!);
    return Result.success(null);
  }

  @override
  Future<Result<void>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await _api.register(name: name, email: email, password: password);
    if (!res.isSuccess) return Result.failure(res.error ?? 'Erreur');
    await _tokenStorage.saveToken(res.data!);
    return Result.success(null);
  }

  @override
  Future<void> logout() => _tokenStorage.clearToken();

  @override
  Future<String?> getToken() => _tokenStorage.readToken();
}
