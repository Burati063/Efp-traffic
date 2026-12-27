import 'package:supabase_flutter/supabase_flutter.dart';

import '../errors.dart';
import '../models.dart';
import '../validators.dart';
import 'function_utils.dart';

/// Shared authentication for the two apps.
///
/// Police app: Police ID + password -> private `<id>@officer.efp.local` account.
/// Citizen app: phone + password -> `<09xxxxxxxx>@citizen.efp.local` account.
class AuthService {
  AuthService(this.client);

  final SupabaseClient client;

  Future<StaffProfile?> restoreProfile() async {
    final session = client.auth.currentSession;
    if (session == null) return null;
    final user = client.auth.currentUser;
    if (user == null) return null;
    return _profile(user.id);
  }

  Future<StaffProfile?> _profile(String userId) async {
    final data = await client.from('profiles').select('*').eq('id', userId).maybeSingle();
    if (data == null) return null;
    return StaffProfile.fromMap(asMap(data));
  }

  Future<StaffProfile> signInOfficer({required String policeId, required String password}) async {
    if (policeId.trim().isEmpty || password.isEmpty) {
      throw ApiException('INVALID_CREDENTIALS');
    }
    final AuthResponse response;
    try {
      response = await client.auth.signInWithPassword(
        email: policeLoginEmail(policeId),
        password: password,
      );
    } on AuthException {
      throw ApiException('INVALID_CREDENTIALS');
    }
    final user = response.user;
    if (user == null) throw ApiException('INVALID_CREDENTIALS');

    final StaffProfile? profile;
    try {
      profile = await _profile(user.id);
    } catch (_) {
      await client.auth.signOut();
      rethrow;
    }
    if (profile == null || !profile.isActive || !profile.isOfficer) {
      await client.auth.signOut();
      throw ApiException('NOT_OFFICER');
    }
    return profile;
  }

  Future<StaffProfile> signInCitizen({required String phone, required String password}) async {
    if (normalizePhone(phone).isEmpty || password.isEmpty) {
      throw ApiException('INVALID_CREDENTIALS');
    }
    final AuthResponse response;
    try {
      response = await client.auth.signInWithPassword(
        email: citizenLoginEmail(phone),
        password: password,
      );
    } on AuthException {
      throw ApiException('INVALID_CREDENTIALS');
    }
    final user = response.user;
    if (user == null) throw ApiException('INVALID_CREDENTIALS');

    final StaffProfile? profile;
    try {
      profile = await _profile(user.id);
    } catch (_) {
      await client.auth.signOut();
      rethrow;
    }
    if (profile == null || !profile.isActive || !profile.isCitizen) {
      await client.auth.signOut();
      throw ApiException('NOT_CITIZEN');
    }
    return profile;
  }

  Future<StaffProfile> registerCitizen({
    required String fullName,
    required String phone,
    required String password,
    required String preferredLanguage,
  }) async {
    final normalized = normalizePhone(phone);
    if (normalized.isEmpty) throw ApiException('INVALID_PHONE');
    if (fullName.trim().length < 2) throw ApiException('FULL_NAME_REQUIRED');
    if (password.length < 8) throw ApiException('PASSWORD_MIN_8');

    try {
      final response = await client.functions.invoke(
        'citizen-register',
        body: {
          'full_name': fullName.trim(),
          'phone': normalized,
          'password': password,
          'preferred_language': preferredLanguage,
        },
      );
      final result = responseMap(response.data);
      if (result['profile'] == null && result['login_email'] == null) {
        throw ApiException('REGISTRATION_FAILED');
      }
    } catch (error) {
      if (error is ApiException) rethrow;
      throw await functionApiException(error);
    }

    return signInCitizen(phone: phone, password: password);
  }

  Future<void> signOut() async {
    await client.auth.signOut();
  }
}
