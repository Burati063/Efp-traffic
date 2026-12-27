import 'package:efp_core/efp_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PoliceAuthState {
  const PoliceAuthState({this.initializing = false, this.loading = false, this.profile, this.errorCode});

  final bool initializing;
  final bool loading;
  final StaffProfile? profile;
  final String? errorCode;
}

class PoliceAuthController extends StateNotifier<PoliceAuthState> {
  PoliceAuthController(this._auth) : super(const PoliceAuthState(initializing: true)) {
    _restore();
  }

  final AuthService _auth;

  Future<void> _restore() async {
    try {
      final profile = await _auth.restoreProfile();
      if (!mounted) return;
      if (profile != null && profile.isActive && profile.isOfficer) {
        state = PoliceAuthState(profile: profile);
      } else {
        if (profile != null) await _auth.signOut();
        if (mounted) state = const PoliceAuthState();
      }
    } catch (_) {
      if (mounted) state = const PoliceAuthState();
    }
  }

  Future<void> signIn({required String policeId, required String password}) async {
    state = const PoliceAuthState(loading: true);
    try {
      final profile = await _auth.signInOfficer(policeId: policeId, password: password);
      if (mounted) state = PoliceAuthState(profile: profile);
    } catch (error) {
      if (mounted) state = PoliceAuthState(errorCode: errorCodeOf(error));
    }
  }

  Future<void> signOut() async {
    state = const PoliceAuthState(loading: true, profile: null);
    try {
      await _auth.signOut();
    } finally {
      if (mounted) state = const PoliceAuthState();
    }
  }
}
