import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medassist_tn/src/core/result.dart';
import 'package:medassist_tn/src/domain/models/user_profile.dart';

class ProfileState {
  const ProfileState({this.isSaving = false, this.errorMessage});

  final bool isSaving;
  final String? errorMessage;

  ProfileState copyWith({bool? isSaving, String? errorMessage}) {
    return ProfileState(
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage,
    );
  }
}

typedef UpdateProfileFn = Future<Result<UserProfile>> Function({
  required String name,
  required String email,
  int? age,
});

class ProfileController extends StateNotifier<ProfileState> {
  ProfileController({required UpdateProfileFn updateProfile})
      : _updateProfile = updateProfile,
        super(const ProfileState());

  final UpdateProfileFn _updateProfile;

  Future<Result<UserProfile>> update(
      {required String name, required String email, int? age}) async {
    state = state.copyWith(isSaving: true, errorMessage: null);
    final res = await _updateProfile(name: name, email: email, age: age);
    state = state.copyWith(isSaving: false, errorMessage: res.error);
    return res;
  }
}
