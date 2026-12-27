import 'package:efp_core/efp_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CitizenAuthState {
  const CitizenAuthState({this.initializing = false, this.loading = false, this.profile, this.errorCode});

  final bool initializing;
  final bool loading;
  final StaffProfile? profile;
  final String? errorCode;
}

class CitizenAuthController extends StateNotifier<CitizenAuthState> {
  CitizenAuthController(this._auth) : super(const CitizenAuthState(initializing: true)) {
    _restore();
  }

  final AuthService _auth;

  Future<void> _restore() async {
    try {
      final profile = await _auth.restoreProfile();
      if (!mounted) return;
      if (profile != null && profile.isActive && profile.isCitizen) {
        state = CitizenAuthState(profile: profile);
      } else {
        if (profile != null) await _auth.signOut();
        if (mounted) state = const CitizenAuthState();
      }
    } catch (_) {
      if (mounted) state = const CitizenAuthState();
    }
  }

  Future<void> signIn({required String phone, required String password}) async {
    state = const CitizenAuthState(loading: true);
    try {
      final profile = await _auth.signInCitizen(phone: phone, password: password);
      if (mounted) state = CitizenAuthState(profile: profile);
    } catch (error) {
      if (mounted) state = CitizenAuthState(errorCode: errorCodeOf(error));
    }
  }

  Future<void> register({
    required String fullName,
    required String phone,
    required String password,
    required String preferredLanguage,
  }) async {
    state = const CitizenAuthState(loading: true);
    try {
      final profile = await _auth.registerCitizen(
        fullName: fullName,
        phone: phone,
        password: password,
        preferredLanguage: preferredLanguage,
      );
      if (mounted) state = CitizenAuthState(profile: profile);
    } catch (error) {
      if (mounted) state = CitizenAuthState(errorCode: errorCodeOf(error));
    }
  }

  void clearError() {
    if (state.profile == null && state.errorCode != null && !state.loading) {
      state = const CitizenAuthState();
    }
  }

  Future<void> signOut() async {
    state = const CitizenAuthState(loading: true);
    try {
      await _auth.signOut();
    } finally {
      if (mounted) state = const CitizenAuthState();
    }
  }
}
