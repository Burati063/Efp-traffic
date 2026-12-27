import 'dart:convert';

import '../errors.dart';
import '../validators.dart';

/// Reads the JSON body sent by an Edge Function through supabase_flutter.
Map<String, dynamic> responseMap(dynamic data) {
  if (data is Map) return Map<String, dynamic>.from(data);
  if (data is String && data.isNotEmpty) {
    try {
      final decoded = jsonDecode(data);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {
      // Not JSON.
    }
  }
  return <String, dynamic>{};
}

/// Extracts the application error code from a FunctionsHttpError, falling back
/// to text matching and network detection.
Future<String> functionErrorCode(Object error) async {
  try {
    final dynamic dynamicError = error;
    final dynamic context = dynamicError.context;
    final dynamic body = await context.json();
    if (body is Map && body['error'] is String) {
      return body['error'] as String;
    }
    if (body is Map && body['message'] is String) {
      final code = errorCodeOf(body['message']);
      if (code != 'UNKNOWN') return code;
    }
  } catch (_) {
    // Fall through to text matching.
  }
  if (isNetworkFailure(error)) return 'NETWORK';
  return errorCodeOf(error);
}

Future<ApiException> functionApiException(Object error) async => ApiException(await functionErrorCode(error));
