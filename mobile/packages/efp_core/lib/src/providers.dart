import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'models.dart';
import 'services/auth_service.dart';
import 'services/catalogue_repository.dart';
import 'services/payment_repository.dart';
import 'services/penalty_repository.dart';

/// Overridden in each app's main() with a real SharedPreferences instance.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Override sharedPreferencesProvider in main()');
});

final supabaseClientProvider = Provider<SupabaseClient>((ref) => Supabase.instance.client);

final localeControllerProvider =
    StateNotifierProvider<LocaleController, Locale>((ref) => LocaleController(ref.watch(sharedPreferencesProvider)));

class LocaleController extends StateNotifier<Locale> {
  LocaleController(this._prefs) : super(_initialLocale(_prefs));

  final SharedPreferences _prefs;

  static Locale _initialLocale(SharedPreferences prefs) {
    final saved = prefs.getString('app_locale');
    if (saved == 'am' || saved == 'en') return Locale(saved!);
    final device = PlatformDispatcher.instance.locale.languageCode;
    return Locale(device == 'am' ? 'am' : 'en');
  }

  Future<void> setLocale(String languageCode) async {
    final code = languageCode == 'am' ? 'am' : 'en';
    if (state.languageCode == code) return;
    state = Locale(code);
    await _prefs.setString('app_locale', code);
  }
}

final authServiceProvider = Provider<AuthService>((ref) => AuthService(ref.watch(supabaseClientProvider)));

final catalogueRepositoryProvider = Provider<CatalogueRepository>(
  (ref) => CatalogueRepository(ref.watch(supabaseClientProvider), ref.watch(sharedPreferencesProvider)),
);

/// Active penalty catalogue with offline fallback from the phone cache.
final catalogueProvider = FutureProvider<CatalogueData>(
  (ref) => ref.watch(catalogueRepositoryProvider).load(),
);

final penaltyRepositoryProvider = Provider<PenaltyRepository>(
  (ref) => PenaltyRepository(ref.watch(supabaseClientProvider)),
);

final paymentRepositoryProvider = Provider<PaymentRepository>(
  (ref) => PaymentRepository(ref.watch(supabaseClientProvider)),
);
