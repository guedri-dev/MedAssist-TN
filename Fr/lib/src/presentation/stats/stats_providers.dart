import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medassist_tn/src/data/remote/stats_api.dart';
import 'package:medassist_tn/src/domain/models/stats.dart';
import 'package:medassist_tn/src/presentation/auth/auth_providers.dart';

final statsApiProvider = Provider<StatsApi>((ref) {
  return StatsApi(ref.watch(apiClientProvider));
});

final statsMeProvider = FutureProvider<Stats>((ref) async {
  final token = await ref.watch(authRepositoryProvider).getToken();
  if (token == null || token.isEmpty) {
    throw 'Non authentifié';
  }

  final res = await ref.watch(statsApiProvider).me(token: token);
  if (res.isSuccess && res.data != null) return res.data!;
  throw res.error ?? 'Erreur';
});

final statsAdminProvider = FutureProvider<Stats>((ref) async {
  final token = await ref.watch(authRepositoryProvider).getToken();
  if (token == null || token.isEmpty) {
    throw 'Non authentifié';
  }

  final res = await ref.watch(statsApiProvider).admin(token: token);
  if (res.isSuccess && res.data != null) return res.data!;
  throw res.error ?? 'Erreur';
});
