import 'package:efp_core/efp_core.dart';
import 'package:flutter_test/flutter_test.dart';

PenaltyDraft _draft({
  String licence = 'AA-100001',
  String name = 'Abebe Kebede',
  String phone = '0912345678',
  String category = 'cat-1',
  String offence = 'off-1',
  double amount = 100,
}) {
  return PenaltyDraft(
    id: '11111111-1111-4111-8111-111111111111',
    licenceNumber: licence,
    fullName: name,
    phone: phone,
    licenceLevel: 'Automobile',
    vehicleType: 'private',
    categoryId: category,
    offenceId: offence,
    amount: amount,
    penaltyDate: DateTime(2026, 12, 27),
    language: 'en',
    notes: null,
  );
}

void main() {
  group('phone helpers', () {
    test('normalizes local and international Ethiopian numbers', () {
      expect(normalizePhone('0912345678'), '+251912345678');
      expect(normalizePhone('0912 345 678'), '+251912345678');
      expect(normalizePhone('+251912345678'), '+251912345678');
      expect(normalizePhone('251912345678'), '+251912345678');
      expect(normalizePhone('712345678'), '+251712345678');
      expect(normalizePhone('0812345678'), '');
      expect(normalizePhone('12345'), '');
    });

    test('converts back to local format', () {
      expect(localPhone('+251912345678'), '0912345678');
      expect(localPhone('712345678'), '0712345678');
      expect(localPhone('bad'), '');
    });

    test('builds private login emails', () {
      expect(policeLoginEmail('FP-001'), 'fp001@officer.efp.local');
      expect(citizenLoginEmail('0912345678'), '0912345678@citizen.efp.local');
    });
  });

  group('formatting', () {
    test('formats amounts with separators and two decimals', () {
      expect(formatAmount(100), '100.00');
      expect(formatAmount(1250.5), '1,250.50');
    });

    test('normalizes reference input', () {
      expect(normalizeReferenceInput(' et-tp-2026-000001 '), 'ET-TP-2026-000001');
      expect(normalizeReferenceInput('ET TP 2026 000001'), 'ETTP2026000001');
    });
  });

  group('validatePenaltyDraft', () {
    test('accepts a complete valid draft', () {
      expect(validatePenaltyDraft(_draft(), minAmount: 100, maxAmount: 200), isNull);
    });

    test('rejects a missing licence', () {
      expect(validatePenaltyDraft(_draft(licence: ' '), minAmount: 100, maxAmount: 200), 'LICENCE_REQUIRED');
    });

    test('rejects a missing name', () {
      expect(validatePenaltyDraft(_draft(name: ''), minAmount: 100, maxAmount: 200), 'NAME_REQUIRED');
    });

    test('rejects an invalid phone', () {
      expect(validatePenaltyDraft(_draft(phone: '12345'), minAmount: 100, maxAmount: 200), 'INVALID_PHONE');
    });

    test('rejects a missing category or offence', () {
      expect(validatePenaltyDraft(_draft(category: ''), minAmount: 100, maxAmount: 200), 'INVALID_CATEGORY');
      expect(validatePenaltyDraft(_draft(offence: ''), minAmount: 100, maxAmount: 200), 'INVALID_OFFENCE');
    });

    test('enforces the category amount range', () {
      expect(validatePenaltyDraft(_draft(amount: 50), minAmount: 100, maxAmount: 200), 'AMOUNT_OUT_OF_RANGE');
      expect(validatePenaltyDraft(_draft(amount: 250), minAmount: 100, maxAmount: 200), 'AMOUNT_OUT_OF_RANGE');
      expect(validatePenaltyDraft(_draft(amount: 200), minAmount: 100, maxAmount: 200), isNull);
    });
  });

  group('network failure detection', () {
    test('detects common network errors', () {
      expect(isNetworkFailure(Exception('SocketException: Failed host lookup')), isTrue);
      expect(isNetworkFailure(Exception('Connection closed before full header was received')), isTrue);
      expect(isNetworkFailure(Exception('TimeoutException after 0:00:10')), isTrue);
    });

    test('does not flag application errors', () {
      expect(isNetworkFailure(ApiException('AMOUNT_OUT_OF_RANGE')), isFalse);
      expect(isNetworkFailure(Exception('unexpected token')), isFalse);
    });
  });
}
