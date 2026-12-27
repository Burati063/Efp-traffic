import 'package:efp_core/efp_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:police_app/src/pending_penalty_store.dart';

void main() {
  PenaltyDraft buildDraft() => PenaltyDraft(
        id: '33333333-3333-4333-8333-333333333333',
        licenceNumber: 'AA-100001',
        fullName: 'Abebe Kebede',
        phone: '0912345678',
        licenceLevel: 'Automobile',
        vehicleType: 'private',
        categoryId: 'cat-2',
        offenceId: 'off-2',
        amount: 150,
        penaltyDate: DateTime(2026, 12, 27),
        language: 'en',
        notes: 'queued note',
      );

  test('PendingPenalty round-trips through the SQLite row', () {
    final pending = PendingPenalty(draft: buildDraft(), createdAt: DateTime(2026, 12, 27, 10, 30));
    final restored = PendingPenalty.fromRow(pending.toRow());

    expect(restored.draft.id, pending.draft.id);
    expect(restored.draft.licenceNumber, 'AA-100001');
    expect(restored.draft.amount, 150);
    expect(restored.draft.offenceId, 'off-2');
    expect(restored.draft.notes, 'queued note');
    expect(restored.createdAt, pending.createdAt);
    expect(restored.lastError, isNull);
    expect(restored.attempts, 0);
  });

  test('PendingPenalty keeps failure metadata for retry UI', () {
    final pending = PendingPenalty(draft: buildDraft(), createdAt: DateTime(2026, 12, 27, 10, 30));
    final row = pending.toRow();
    row['last_error'] = 'NETWORK';
    row['attempts'] = 2;
    final loaded = PendingPenalty.fromRow(row);
    expect(loaded.lastError, 'NETWORK');
    expect(loaded.attempts, 2);
  });
}
