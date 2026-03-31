import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medassist_tn/src/core/result.dart';
import 'package:medassist_tn/src/data/remote/user_api.dart';
import 'package:medassist_tn/src/domain/models/user_profile.dart';
import 'package:medassist_tn/src/presentation/auth/auth_providers.dart';
import 'package:medassist_tn/src/presentation/data/data_providers.dart';
import 'package:medassist_tn/src/presentation/profile/profile_controller.dart';

final profileControllerProvider =
    StateNotifierProvider<ProfileController, ProfileState>((ref) {
  Future<Result<UserProfile>> updateProfile(
      {required String name, required String email, int? age}) async {
    final token = await ref.read(authRepositoryProvider).getToken();
    if (token == null || token.isEmpty) {
      return Result.failure('Non authentifié');
    }

    final UserApi api = ref.read(userApiProvider);
    final res =
        await api.updateMe(token: token, name: name, email: email, age: age);

    if (res.isSuccess) {
      ref.invalidate(userProfileProvider);
    }

    return res;
  }

  return ProfileController(updateProfile: updateProfile);
});
