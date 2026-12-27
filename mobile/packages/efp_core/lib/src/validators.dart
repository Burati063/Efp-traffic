import 'package:intl/intl.dart';

import 'models.dart';

final NumberFormat _moneyFormat = NumberFormat('#,##0.00', 'en_US');
final DateFormat _dateFormat = DateFormat('dd MMM yyyy');
final DateFormat _dateTimeFormat = DateFormat('dd MMM yyyy, HH:mm');

/// Formats an amount with thousands separators and two decimals (e.g. 1,250.00).
String formatAmount(num value) => _moneyFormat.format(value);

String formatDateOnly(DateTime? date) => date == null ? '—' : _dateFormat.format(date.toLocal());

String formatDateTimeDisplay(DateTime? date) => date == null ? '—' : _dateTimeFormat.format(date.toLocal());

/// Converts Ethiopian mobile numbers to E.164 (+2519XXXXXXXX / +2517XXXXXXXX).
/// Returns an empty string when the number is not valid.
String normalizePhone(String input) {
  var digits = input.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.startsWith('251')) {
    digits = digits.substring(3);
  } else if (digits.startsWith('0')) {
    digits = digits.substring(1);
  }
  if (digits.length == 9 && (digits.startsWith('9') || digits.startsWith('7'))) {
    return '+251$digits';
  }
  return '';
}

bool isValidEthiopianPhone(String input) => normalizePhone(input).isNotEmpty;

/// Local format 09XXXXXXXX / 07XXXXXXXX for display and pseudo emails.
String localPhone(String input) {
  final normalized = normalizePhone(input);
  if (normalized.isEmpty) return '';
  return '0${normalized.substring(4)}';
}

/// Police app sign-in uses Police ID + password. The ID maps to a private
/// Supabase email that the admin-users Edge Function also uses when creating
/// the account.
String policeLoginEmail(String policeId) {
  final cleaned = policeId.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();
  return '$cleaned@officer.efp.local';
}

/// Citizen app sign-in uses phone number + password.
String citizenLoginEmail(String phone) => '${localPhone(phone)}@citizen.efp.local';

String normalizeReferenceInput(String input) => input.trim().toUpperCase().replaceAll(RegExp(r'\s+'), '');

/// Client-side validation that mirrors the server-side checks in issue_penalty.
/// Returns an error code or null when the draft is valid.
String? validatePenaltyDraft(
  PenaltyDraft draft, {
  required double minAmount,
  required double maxAmount,
}) {
  if (draft.licenceNumber.trim().isEmpty) return 'LICENCE_REQUIRED';
  if (draft.fullName.trim().isEmpty) return 'NAME_REQUIRED';
  if (normalizePhone(draft.phone).isEmpty) return 'INVALID_PHONE';
  if (draft.categoryId.isEmpty) return 'INVALID_CATEGORY';
  if (draft.offenceId.isEmpty) return 'INVALID_OFFENCE';
  if (!draft.amount.isFinite || draft.amount < minAmount - 0.001 || draft.amount > maxAmount + 0.001) {
    return 'AMOUNT_OUT_OF_RANGE';
  }
  return null;
}

/// True when an error is likely caused by a missing or unstable connection, so
/// the Police app should keep the draft in the offline queue instead of
/// showing a validation error.
bool isNetworkFailure(Object error) {
  final text = error.toString().toLowerCase();
  const markers = [
    'socketexception',
    'failed host lookup',
    'connection refused',
    'connection closed',
    'connection reset',
    'network is unreachable',
    'no address associated',
    'timed out',
    'timeoutexception',
    'clientexception',
    'xmlhttprequest error',
    'software caused connection abort',
    'failed to fetch',
    'networkerror',
  ];
  if (markers.any(text.contains)) return true;
  if (text.contains('postgrestexception') && (text.contains('socket') || text.contains('timeout'))) return true;
  return false;
}
