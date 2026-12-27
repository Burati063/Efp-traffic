import 'package:efp_core/efp_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_controller.dart';

/// True while the login/register screen is open for a guest user.
final loginVisibleProvider = StateProvider<bool>((ref) => false);

final citizenAuthControllerProvider =
    StateNotifierProvider<CitizenAuthController, CitizenAuthState>((ref) {
  return CitizenAuthController(ref.watch(authServiceProvider));
});

/// Penalties linked to the signed-in citizen's phone (RLS enforced).
final myPenaltiesProvider = FutureProvider.autoDispose<List<PenaltyListItem>>((ref) async {
  final profile = ref.watch(citizenAuthControllerProvider).profile;
  if (profile == null) return const [];
  return ref.watch(paymentRepositoryProvider).myPenalties();
});

/// SMS log rows for the signed-in citizen's phone (RLS enforced).
final mySmsLogsProvider = FutureProvider.autoDispose<List<SmsLogEntry>>((ref) async {
  final profile = ref.watch(citizenAuthControllerProvider).profile;
  if (profile == null) return const [];
  return ref.watch(paymentRepositoryProvider).mySmsLogs();
});
