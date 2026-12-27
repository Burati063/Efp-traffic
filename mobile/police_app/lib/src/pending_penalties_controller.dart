import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:efp_core/efp_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'pending_penalty_store.dart';
import 'providers.dart';

class PendingPenaltiesState {
  const PendingPenaltiesState({
    this.items = const [],
    this.syncing = false,
    this.online = true,
    this.initialized = false,
    this.lastSynced,
    this.lastFailed,
  });

  final List<PendingPenalty> items;
  final bool syncing;
  final bool online;
  final bool initialized;
  final int? lastSynced;
  final int? lastFailed;

  PendingPenaltiesState copyWith({
    List<PendingPenalty>? items,
    bool? syncing,
    bool? online,
    bool? initialized,
    int? lastSynced,
    int? lastFailed,
    bool clearLastResult = false,
  }) {
    return PendingPenaltiesState(
      items: items ?? this.items,
      syncing: syncing ?? this.syncing,
      online: online ?? this.online,
      initialized: initialized ?? this.initialized,
      lastSynced: clearLastResult ? null : (lastSynced ?? this.lastSynced),
      lastFailed: clearLastResult ? null : (lastFailed ?? this.lastFailed),
    );
  }
}

/// Result returned to the form screen after a submit attempt.
class SubmissionOutcome {
  const SubmissionOutcome._({this.result, this.sms, this.pending, this.error});

  final IssueResult? result;
  final SmsSendResult? sms;
  final PendingPenalty? pending;
  final Object? error;

  bool get isIssued => result != null;
  bool get isQueued => pending != null;

  factory SubmissionOutcome.success({required IssueResult result, required SmsSendResult sms}) =>
      SubmissionOutcome._(result: result, sms: sms);

  factory SubmissionOutcome.queued(PendingPenalty pending) => SubmissionOutcome._(pending: pending);

  factory SubmissionOutcome.failure(Object error) => SubmissionOutcome._(error: error);
}

/// Owns the offline queue, connectivity listener and sync loop.
class PendingPenaltiesController extends StateNotifier<PendingPenaltiesState> {
  PendingPenaltiesController(this._ref) : super(const PendingPenaltiesState()) {
    _init();
  }

  final Ref _ref;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  PendingPenaltyStore get _store => _ref.read(pendingPenaltyStoreProvider);
  PenaltyRepository get _repo => _ref.read(penaltyRepositoryProvider);

  static bool _isOnline(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);

  Future<void> _init() async {
    try {
      final items = await _store.list();
      if (mounted) state = state.copyWith(items: items, initialized: true);
    } catch (_) {
      if (mounted) state = state.copyWith(initialized: true);
    }

    try {
      final results = await Connectivity().checkConnectivity();
      if (mounted) state = state.copyWith(online: _isOnline(results));
    } catch (_) {
      // Connectivity is unknown; keep the optimistic default and let requests
      // decide whether the phone is really online.
    }

    try {
      _subscription = Connectivity().onConnectivityChanged.listen((results) {
        if (!mounted) return;
        final online = _isOnline(results);
        state = state.copyWith(online: online);
        if (online && state.items.isNotEmpty) unawaited(sync());
      });
    } catch (_) {
      // Some platforms/tests do not expose connectivity events.
    }

    if (state.online && state.items.isNotEmpty) unawaited(sync());
  }

  /// Issues online, or stores the draft in SQLite when the network is down.
  Future<SubmissionOutcome> submit(PenaltyDraft draft) async {
    try {
      final result = await _repo.issuePenalty(draft);
      final sms = await _repo.sendSms(result.penalty.id, language: draft.language);
      _ref.read(recentPenaltiesTickProvider.notifier).state++;
      return SubmissionOutcome.success(result: result, sms: sms);
    } catch (error) {
      if (isNetworkFailure(error)) {
        final pending = PendingPenalty(draft: draft, createdAt: DateTime.now());
        try {
          await _store.add(pending);
          final items = await _store.list();
          if (mounted) state = state.copyWith(items: items, online: false);
          return SubmissionOutcome.queued(pending);
        } catch (storeError) {
          return SubmissionOutcome.failure(storeError);
        }
      }
      return SubmissionOutcome.failure(error);
    }
  }

  /// Sends every queued draft with its original UUID. Safe to call repeatedly.
  Future<void> sync() async {
    if (state.syncing || state.items.isEmpty) return;
    state = state.copyWith(syncing: true, clearLastResult: true);
    var synced = 0;
    var failed = 0;

    for (final pending in List<PendingPenalty>.from(state.items)) {
      try {
        final result = await _repo.issuePenalty(pending.draft);
        await _repo.sendSms(result.penalty.id, language: pending.draft.language);
        await _store.remove(pending.draft.id);
        synced++;
        if (mounted) {
          state = state.copyWith(
            items: state.items.where((item) => item.draft.id != pending.draft.id).toList(),
          );
        }
      } catch (error) {
        failed++;
        final network = isNetworkFailure(error);
        final code = network ? 'NETWORK' : errorCodeOf(error);
        await _store.markFailure(pending.draft.id, code, pending.attempts + 1);
        final items = await _store.list();
        if (mounted) {
          state = state.copyWith(items: items, online: network ? false : state.online);
        }
        if (network) break;
      }
    }

    final items = await _store.list();
    if (mounted) {
      state = state.copyWith(
        items: items,
        syncing: false,
        lastSynced: synced,
        lastFailed: failed,
      );
    }
    if (synced > 0) _ref.read(recentPenaltiesTickProvider.notifier).state++;
  }

  Future<void> discard(String draftId) async {
    await _store.remove(draftId);
    final items = await _store.list();
    if (mounted) state = state.copyWith(items: items);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
