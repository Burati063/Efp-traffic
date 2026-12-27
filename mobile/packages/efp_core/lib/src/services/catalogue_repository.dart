import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models.dart';

/// Loads the active penalty catalogue from Supabase and caches it on the phone,
/// so officers can still issue penalties offline after one successful load.
class CatalogueRepository {
  CatalogueRepository(this._client, this._prefs);

  static const _cacheKey = 'efp_catalogue_cache_v1';

  final SupabaseClient _client;
  final SharedPreferences _prefs;

  Future<CatalogueData> load() async {
    try {
      final categoryRows = await _client
          .from('penalty_categories')
          .select('*')
          .eq('is_active', true)
          .order('category_number', ascending: true);
      final offenceRows = await _client
          .from('penalty_offences')
          .select('*')
          .eq('is_active', true)
          .order('sort_order', ascending: true);

      final data = CatalogueData(
        categories: (categoryRows as List).map((e) => PenaltyCategory.fromMap(asMap(e))).toList(),
        offences: (offenceRows as List).map((e) => PenaltyOffence.fromMap(asMap(e))).toList(),
      );
      try {
        await _prefs.setString(_cacheKey, jsonEncode(data.toJson()));
      } catch (_) {
        // Cache writes are best-effort.
      }
      return data;
    } catch (error, stackTrace) {
      final cached = _prefs.getString(_cacheKey);
      if (cached != null && cached.isNotEmpty) {
        try {
          final decoded = jsonDecode(cached);
          if (decoded is Map) {
            return CatalogueData.fromJson(Map<String, dynamic>.from(decoded));
          }
        } catch (_) {
          // Fall through to the original error.
        }
      }
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
