import 'dart:ui' show Locale;

import 'package:efp_core/efp_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('LookupPenalty reads payment_ref and status helpers', () {
    final penalty = LookupPenalty.fromMap({
      'id': 'pen-1',
      'reference_number': 'ET-TP-2026-000001',
      'full_name': 'Abebe Kebede',
      'licence_number': 'AA-100001',
      'category_name_en': '6th Category',
      'category_name_am': '6ኛ ምድብ',
      'offence_name_en': 'Violated a red traffic light',
      'offence_name_am': 'ቀይ መብራት ተላልፏል',
      'amount': 500,
      'penalty_date': '2026-12-27',
      'status': 'ISSUED',
      'payment_method': null,
      'payment_ref': null,
      'paid_at': null,
    });
    expect(penalty.isPayable, isTrue);
    expect(penalty.isPaid, isFalse);
    expect(penalty.categoryFor('am'), '6ኛ ምድብ');
    expect(penalty.offenceFor('en'), 'Violated a red traffic light');

    final updated = penalty.copyWith(status: 'PAID', paymentMethod: 'CHAPA', paymentRef: 'TX-123');
    expect(updated.isPaid, isTrue);
    expect(updated.paymentRef, 'TX-123');
    expect(updated.amount, 500);
  });

  test('PenaltyDraft JSON and RPC params keep the idempotency UUID', () {
    final draft = PenaltyDraft(
      id: '22222222-2222-4222-8222-222222222222',
      licenceNumber: 'aa-100001',
      fullName: ' Hanna Tesfaye ',
      phone: '0912345678',
      licenceLevel: 'Automobile',
      vehicleType: 'private',
      categoryId: 'cat-3',
      offenceId: 'off-3',
      amount: 200,
      penaltyDate: DateTime(2026, 12, 27),
      language: 'am',
      notes: 'note',
    );
    final rpc = draft.rpcParams();
    expect(rpc['p_id'], draft.id);
    expect(rpc['p_licence_number'], 'AA-100001');
    expect(rpc['p_full_name'], 'Hanna Tesfaye');
    expect(rpc['p_penalty_date'], '2026-12-27');
    expect(rpc['p_amount'], 200);

    final restored = PenaltyDraft.fromJson(draft.toJson());
    expect(restored.id, draft.id);
    expect(restored.amount, 200);
    expect(restored.language, 'am');
    expect(restored.notes, 'note');
  });

  test('Annex B actions parse bilingual descriptions', () {
    final actions = parseAnnexBActions([
      {
        'rule_id': 'rule-1',
        'scope': 'private_grave',
        'threshold': 3,
        'action': 'suspend',
        'duration_months': 3,
        'description_en': 'Suspend driving licence for 3 months',
        'description_am': 'የመንጃ ፈቃድ ለ3 ወራት ታገድ',
      },
    ]);
    expect(actions, hasLength(1));
    expect(actions.first.descriptionFor('en'), contains('3 months'));
    expect(actions.first.descriptionFor('am'), contains('3 ወራት'));
    expect(actions.first.threshold, 3);
  });

  test('localizeError maps API codes and network errors', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final am = lookupAppLocalizations(const Locale('am'));
    expect(localizeError(en, ApiException('AMOUNT_OUT_OF_RANGE')), en.errorAmountOutOfRange);
    expect(localizeError(en, ApiException('NETWORK')), en.errorNetwork);
    expect(localizeError(am, ApiException('PENALTY_NOT_FOUND')), am.errorPenaltyNotFound);
    expect(localizeError(en, ApiException('SOMETHING_NEW')), en.errorUnknown);
  });
}
