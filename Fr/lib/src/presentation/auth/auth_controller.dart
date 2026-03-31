import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medassist_tn/src/core/result.dart';
import 'package:medassist_tn/src/domain/auth/auth_repository.dart';

class AuthState {
  const AuthState({this.isLoading = false, this.errorMessage});

  final bool isLoading;
  final String? errorMessage;

  AuthState copyWith({bool? isLoading, String? errorMessage}) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repo) : super(const AuthState());

  final AuthRepository _repo;

  Future<Result<void>> login({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final res = await _repo.login(email: email, password: password);
    state = state.copyWith(isLoading: false, errorMessage: res.error);
    return res;
  }

  Future<Result<void>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final res = await _repo.register(name: name, email: email, password: password);
    state = state.copyWith(isLoading: false, errorMessage: res.error);
    return res;
  }

  Future<void> logout() => _repo.logout();
}
