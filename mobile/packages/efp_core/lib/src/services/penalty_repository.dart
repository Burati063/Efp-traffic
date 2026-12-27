import 'package:supabase_flutter/supabase_flutter.dart';

import '../errors.dart';
import '../models.dart';
import 'function_utils.dart';

/// Penalty issuing, driver search and officer list queries.
class PenaltyRepository {
  PenaltyRepository(this._client);

  static const _listSelect =
      'id, reference_number, amount, penalty_date, status, payment_method, payment_ref, created_at, annex_b_actions, '
      'drivers(full_name, licence_number), penalty_categories(name_en, name_am), penalty_offences(name_en, name_am)';

  final SupabaseClient _client;

  /// Calls the idempotent `issue_penalty` RPC. Passing the same draft UUID more
  /// than once returns the original penalty and never creates a duplicate.
  Future<IssueResult> issuePenalty(PenaltyDraft draft) async {
    try {
      final result = await _client.rpc('issue_penalty', params: draft.rpcParams());
      return IssueResult.fromMap(asMap(result));
    } on PostgrestException catch (error) {
      final code = errorCodeOf(error.message);
      if (code != 'UNKNOWN') throw ApiException(code, error.message);
      rethrow;
    }
  }

  /// Triggers the SMS Edge Function. A failed SMS never cancels an issued
  /// penalty; the result tells the officer what happened.
  Future<SmsSendResult> sendSms(String penaltyId, {String? language}) async {
    try {
      final response = await _client.functions.invoke(
        'send-sms',
        body: {
          'penalty_id': penaltyId,
          if (language == 'en' || language == 'am') 'language': language,
        },
      );
      final map = responseMap(response.data);
      if (map['success'] == true) {
        return SmsSendResult.fromMap(map);
      }
      return SmsSendResult(
        status: 'failed',
        provider: asString(map['provider'], fallback: 'unknown'),
        error: asStringOrNull(map['error']) ?? 'SMS_SEND_FAILED',
      );
    } catch (error) {
      return SmsSendResult(
        status: 'failed',
        provider: 'unknown',
        error: await functionErrorCode(error),
      );
    }
  }

  /// Fuzzy driver search by name, licence number or phone (RPC search_drivers).
  Future<List<Driver>> searchDrivers(String query) async {
    final term = query.trim();
    if (term.length < 2) return const [];
    try {
      final result = await _client.rpc('search_drivers', params: {'p_query': term});
      if (result is! List) return const [];
      return result.map((e) => Driver.fromMap(asMap(e))).toList();
    } on PostgrestException catch (error) {
      final code = errorCodeOf(error.message);
      if (code != 'UNKNOWN') throw ApiException(code, error.message);
      rethrow;
    }
  }

  /// Penalties issued by the signed-in officer, newest first.
  Future<List<PenaltyListItem>> recentPenalties(String officerId, {int limit = 20}) async {
    try {
      final rows = await _client
          .from('penalties')
          .select(_listSelect)
          .eq('officer_id', officerId)
          .order('created_at', ascending: false)
          .limit(limit);
      return (rows as List).map((e) => PenaltyListItem.fromMap(asMap(e))).toList();
    } on PostgrestException catch (error) {
      final code = errorCodeOf(error.message);
      if (code != 'UNKNOWN') throw ApiException(code, error.message);
      rethrow;
    }
  }
}
