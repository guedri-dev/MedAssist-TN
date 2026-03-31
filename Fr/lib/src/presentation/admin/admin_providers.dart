import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medassist_tn/src/core/result.dart';
import 'package:medassist_tn/src/data/remote/admin_api.dart';
import 'package:medassist_tn/src/domain/models/admin_user_appointments.dart';
import 'package:medassist_tn/src/domain/models/admin_user.dart';
import 'package:medassist_tn/src/domain/models/admin_user_medications.dart';
import 'package:medassist_tn/src/presentation/auth/auth_providers.dart';

final adminApiProvider = Provider<AdminApi>((ref) {
  return AdminApi(ref.watch(apiClientProvider));
});

final adminUsersProvider = FutureProvider<List<AdminUser>>((ref) async {
  final token = await ref.watch(authRepositoryProvider).getToken();
  if (token == null || token.isEmpty) return [];

  final res = await ref.watch(adminApiProvider).listUsers(token: token);
  if (res.isSuccess) return res.data ?? [];
  throw res.error ?? 'Erreur';
});

final adminAllMedicationsProvider =
    FutureProvider<List<AdminUserMedications>>((ref) async {
  final token = await ref.watch(authRepositoryProvider).getToken();
  if (token == null || token.isEmpty) return [];

  final res =
      await ref.watch(adminApiProvider).listAllMedications(token: token);
  if (res.isSuccess) return res.data ?? [];
  throw res.error ?? 'Erreur';
});

final adminAllAppointmentsProvider =
    FutureProvider<List<AdminUserAppointments>>((ref) async {
  final token = await ref.watch(authRepositoryProvider).getToken();
  if (token == null || token.isEmpty) return [];

  final res =
      await ref.watch(adminApiProvider).listAllAppointments(token: token);
  if (res.isSuccess) return res.data ?? [];
  throw res.error ?? 'Erreur';
});

class AdminController extends StateNotifier<AsyncValue<void>> {
  AdminController({
    required this.updateRoleFn,
    required this.updateUserFn,
    required this.deleteUserFn,
  }) : super(const AsyncData(null));

  final Future<Result<AdminUser>> Function({
    required int userId,
    required String role,
  }) updateRoleFn;

  final Future<Result<AdminUser>> Function({
    required int userId,
    required String name,
    required String email,
    int? age,
  }) updateUserFn;

  final Future<Result<void>> Function({
    required int userId,
  }) deleteUserFn;

  Future<String?> updateRole(
      {required int userId, required String role}) async {
    state = const AsyncLoading();
    try {
      final res = await updateRoleFn(userId: userId, role: role);
      state = const AsyncData(null);
      if (res.isSuccess) return null;
      return res.error ?? 'Erreur';
    } catch (e) {
      state = const AsyncData(null);
      return e.toString();
    }
  }

  Future<String?> updateUser({
    required int userId,
    required String name,
    required String email,
    int? age,
  }) async {
    state = const AsyncLoading();
    try {
      final res = await updateUserFn(
        userId: userId,
        name: name,
        email: email,
        age: age,
      );
      state = const AsyncData(null);
      if (res.isSuccess) return null;
      return res.error ?? 'Erreur';
    } catch (e) {
      state = const AsyncData(null);
      return e.toString();
    }
  }

  Future<String?> deleteUser({required int userId}) async {
    state = const AsyncLoading();
    try {
      final res = await deleteUserFn(userId: userId);
      state = const AsyncData(null);
      if (res.isSuccess) return null;
      return res.error ?? 'Erreur';
    } catch (e) {
      state = const AsyncData(null);
      return e.toString();
    }
  }
}

final adminControllerProvider =
    StateNotifierProvider<AdminController, AsyncValue<void>>((ref) {
  Future<Result<AdminUser>> updateRoleFn({
    required int userId,
    required String role,
  }) async {
    final token = await ref.read(authRepositoryProvider).getToken();
    if (token == null || token.isEmpty) {
      return Result.failure('Non authentifié');
    }

    return ref.read(adminApiProvider).updateUserRole(
          token: token,
          userId: userId,
          role: role,
        );
  }

  Future<Result<AdminUser>> updateUserFn({
    required int userId,
    required String name,
    required String email,
    int? age,
  }) async {
    final token = await ref.read(authRepositoryProvider).getToken();
    if (token == null || token.isEmpty) {
      return Result.failure('Non authentifié');
    }

    return ref.read(adminApiProvider).updateUser(
          token: token,
          userId: userId,
          name: name,
          email: email,
          age: age,
        );
  }

  Future<Result<void>> deleteUserFn({
    required int userId,
  }) async {
    final token = await ref.read(authRepositoryProvider).getToken();
    if (token == null || token.isEmpty) {
      return Result.failure('Non authentifié');
    }

    return ref.read(adminApiProvider).deleteUser(
          token: token,
          userId: userId,
        );
  }

  return AdminController(
    updateRoleFn: updateRoleFn,
    updateUserFn: updateUserFn,
    deleteUserFn: deleteUserFn,
  );
});
