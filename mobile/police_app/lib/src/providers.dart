import 'package:efp_core/efp_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_controller.dart';
import 'pending_penalties_controller.dart';
import 'pending_penalty_store.dart';

final policeAuthControllerProvider =
    StateNotifierProvider<PoliceAuthController, PoliceAuthState>((ref) {
  return PoliceAuthController(ref.watch(authServiceProvider));
});

final pendingPenaltyStoreProvider = Provider<PendingPenaltyStore>((ref) => PendingPenaltyStore());

/// Incrementing this provider refreshes the "Recent penalties" list.
final recentPenaltiesTickProvider = StateProvider<int>((ref) => 0);

final pendingPenaltiesProvider =
    StateNotifierProvider<PendingPenaltiesController, PendingPenaltiesState>((ref) {
  return PendingPenaltiesController(ref);
});

/// Penalties issued by the signed-in officer. The list is capped at 50 rows.
final recentPenaltiesProvider = FutureProvider.autoDispose<List<PenaltyListItem>>((ref) async {
  ref.watch(recentPenaltiesTickProvider);
  final profile = ref.watch(policeAuthControllerProvider).profile;
  if (profile == null) return const [];
  return ref.watch(penaltyRepositoryProvider).recentPenalties(profile.id, limit: 50);
});
