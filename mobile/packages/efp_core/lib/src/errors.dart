import '../l10n/generated/app_localizations.dart';
import 'validators.dart';

/// Error carrying a backend error code (RPC / Edge Function).
class ApiException implements Exception {
  ApiException(this.code, [this.detail]);

  final String code;
  final String? detail;

  @override
  String toString() => detail == null || detail!.isEmpty ? code : '$code: $detail';
}

const _knownCodes = <String>[
  'NOT_AUTHORIZED',
  'UNAUTHENTICATED',
  'INVALID_CREDENTIALS',
  'NOT_OFFICER',
  'NOT_CITIZEN',
  'PENALTY_NOT_FOUND',
  'PENALTY_NOT_PAYABLE',
  'PENALTY_CANCELLED',
  'INVALID_PHONE',
  'LICENCE_REQUIRED',
  'NAME_REQUIRED',
  'INVALID_CATEGORY',
  'INVALID_OFFENCE',
  'AMOUNT_OUT_OF_RANGE',
  'CHAPA_INIT_FAILED',
  'CHAPA_VERIFY_FAILED',
  'PAYMENT_NOT_FOUND',
  'PAYMENT_MISMATCH',
  'SMS_SEND_FAILED',
  'PHONE_TAKEN',
  'EMAIL_TAKEN',
  'PASSWORD_MIN_8',
  'FULL_NAME_REQUIRED',
  'USER_CREATE_FAILED',
  'REGISTRATION_FAILED',
  'PENALTY_ID_CONFLICT',
];

String errorCodeOf(Object? error) {
  if (error == null) return 'UNKNOWN';
  if (error is ApiException) return error.code;
  final text = error.toString();
  for (final code in _knownCodes) {
    if (text.contains(code)) return code;
  }
  return 'UNKNOWN';
}

String localizeError(AppLocalizations l10n, Object? error) {
  if (error is ApiException) return _localizeCode(l10n, error.code, error.detail);
  final text = error?.toString() ?? '';
  for (final code in _knownCodes) {
    if (text.contains(code)) return _localizeCode(l10n, code, text);
  }
  if (isNetworkFailure(error ?? '')) return l10n.errorNetwork;
  return l10n.errorUnknown;
}

String _localizeCode(AppLocalizations l10n, String code, String? detail) {
  switch (code) {
    case 'NOT_AUTHORIZED':
    case 'UNAUTHENTICATED':
      return l10n.errorNotAuthorized;
    case 'INVALID_CREDENTIALS':
      return l10n.invalidCredentials;
    case 'NOT_OFFICER':
      return l10n.notOfficerAccount;
    case 'NOT_CITIZEN':
      return l10n.notCitizenAccount;
    case 'PENALTY_NOT_FOUND':
      return l10n.errorPenaltyNotFound;
    case 'PENALTY_NOT_PAYABLE':
      return l10n.errorPenaltyNotPayable;
    case 'PENALTY_CANCELLED':
      return l10n.errorPenaltyCancelled;
    case 'INVALID_PHONE':
      return l10n.errorInvalidPhone;
    case 'LICENCE_REQUIRED':
      return l10n.licenceNumber;
    case 'NAME_REQUIRED':
    case 'FULL_NAME_REQUIRED':
      return l10n.errorFullNameRequired;
    case 'INVALID_CATEGORY':
      return l10n.validationCategory;
    case 'INVALID_OFFENCE':
      return l10n.validationCategory;
    case 'AMOUNT_OUT_OF_RANGE':
      return l10n.errorAmountOutOfRange;
    case 'NETWORK':
      return l10n.errorNetwork;
    case 'CHAPA_INIT_FAILED':
      return l10n.errorChapaInit;
    case 'CHAPA_VERIFY_FAILED':
      return l10n.errorChapaVerify;
    case 'PAYMENT_NOT_FOUND':
    case 'PAYMENT_MISMATCH':
      return l10n.errorPaymentMismatch;
    case 'SMS_SEND_FAILED':
      return l10n.errorSmsFailed;
    case 'PHONE_TAKEN':
    case 'EMAIL_TAKEN':
      return l10n.errorPhoneTaken;
    case 'PASSWORD_MIN_8':
      return l10n.errorPasswordMin;
    case 'USER_CREATE_FAILED':
    case 'REGISTRATION_FAILED':
      return l10n.registrationFailed;
    default:
      return detail != null && detail.isNotEmpty && detail != code
          ? l10n.errorUnknown
          : l10n.errorUnknown;
  }
}
