import 'package:efp_core/efp_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';
import 'screens/penalty_details_screen.dart';

/// Looks up a penalty by reference and opens its details screen. Used by the
/// history and messages tabs, where only list rows are available.
Future<void> openPenaltyByReference(
  BuildContext context,
  WidgetRef ref,
  String reference, {
  LookupPenalty? alreadyLoaded,
}) async {
  final l10n = AppLocalizations.of(context);
  final navigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);
  var penalty = alreadyLoaded;
  if (penalty == null) {
    try {
      penalty = await ref.read(paymentRepositoryProvider).lookupPenalty(reference);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(localizeError(l10n, error))));
      return;
    }
  }
  final found = penalty;
  if (found == null) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.notFoundReference)));
    return;
  }
  await navigator.push(MaterialPageRoute(builder: (_) => PenaltyDetailsScreen(penalty: found)));
  ref.invalidate(myPenaltiesProvider);
  ref.invalidate(mySmsLogsProvider);
}
