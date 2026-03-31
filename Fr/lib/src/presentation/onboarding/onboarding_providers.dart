import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medassist_tn/src/data/local/onboarding_storage.dart';

final onboardingStorageProvider = Provider<OnboardingStorage>((ref) {
  return OnboardingStorage();
});

final onboardingCompletedProvider = FutureProvider<bool>((ref) async {
  return ref.watch(onboardingStorageProvider).isCompleted();
});
