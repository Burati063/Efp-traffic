import 'package:supabase_flutter/supabase_flutter.dart';

import '../errors.dart';
import '../models.dart';
import '../validators.dart';
import 'function_utils.dart';

/// Citizen lookup, Chapa payment and personal history queries.
class PaymentRepository {
  PaymentRepository(this._client);

  static const _listSelect =
      'id, reference_number, amount, penalty_date, status, payment_method, payment_ref, created_at, annex_b_actions, '
      'drivers(full_name, licence_number), penalty_categories(name_en, name_am), penalty_offences(name_en, name_am)';

  final SupabaseClient _client;

  /// Public reference lookup (works without sign-in).
  Future<LookupPenalty?> lookupPenalty(String reference) async {
    final normalized = normalizeReferenceInput(reference);
    if (normalized.isEmpty) return null;
    try {
      final result = await _client.rpc('lookup_penalty', params: {'p_reference': normalized});
      if (result is List && result.isNotEmpty) {
        return LookupPenalty.fromMap(asMap(result.first));
      }
      return null;
    } on PostgrestException catch (error) {
      final code = errorCodeOf(error.message);
      if (code != 'UNKNOWN') throw ApiException(code, error.message);
      rethrow;
    }
  }

  /// Creates a PENDING payment and either starts a real Chapa checkout or
  /// returns a simulated transaction reference.
  Future<InitiatePaymentResult> initiateChapa(String penaltyId) async {
    try {
      final response = await _client.functions.invoke(
        'initiate-chapa-payment',
        body: {'penalty_id': penaltyId},
      );
      final result = InitiatePaymentResult.fromMap(responseMap(response.data));
      if (result.txRef.isEmpty) throw ApiException('CHAPA_INIT_FAILED');
      return result;
    } catch (error) {
      if (error is ApiException) rethrow;
      throw await functionApiException(error);
    }
  }

  /// Asks the server to verify the transaction with Chapa and settle it.
  Future<VerifyPaymentResult> verifyChapa(String txRef) async {
    try {
      final response = await _client.functions.invoke(
        'verify-chapa-payment',
        body: {'tx_ref': txRef},
      );
      return VerifyPaymentResult.fromMap(responseMap(response.data), txRef);
    } catch (error) {
      throw await functionApiException(error);
    }
  }

  /// Penalties for the signed-in citizen. RLS limits rows to the user's phone.
  Future<List<PenaltyListItem>> myPenalties() async {
    final rows = await _client
        .from('penalties')
        .select(_listSelect)
        .order('created_at', ascending: false);
    return (rows as List).map((e) => PenaltyListItem.fromMap(asMap(e))).toList();
  }

  /// SMS messages sent to the signed-in citizen's phone. RLS limits rows.
  Future<List<SmsLogEntry>> mySmsLogs() async {
    final rows = await _client
        .from('sms_logs')
        .select(
          'id, phone, message, provider, status, sent_at, created_at, penalty:penalties!sms_logs_penalty_id_fkey(reference_number)',
        )
        .order('created_at', ascending: false)
        .limit(100);
    return (rows as List).map((e) => SmsLogEntry.fromMap(asMap(e))).toList();
  }
}
