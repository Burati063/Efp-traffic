import 'package:efp_core/efp_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:citizen_app/src/screens/penalty_details_screen.dart';

class _FakePaymentRepository implements PaymentRepository {
  int verifyCalls = 0;
  String? initiatedPenaltyId;
  String? verifiedTxRef;

  @override
  Future<LookupPenalty?> lookupPenalty(String reference) async => null;

  @override
  Future<InitiatePaymentResult> initiateChapa(String penaltyId) async {
    initiatedPenaltyId = penaltyId;
    return const InitiatePaymentResult(
      simulated: true,
      txRef: 'TX-SIM-123',
      amount: 500,
      referenceNumber: 'ET-TP-2026-000001',
    );
  }

  @override
  Future<VerifyPaymentResult> verifyChapa(String txRef) async {
    verifyCalls++;
    verifiedTxRef = txRef;
    return VerifyPaymentResult(paid: true, status: 'success', txRef: txRef, simulated: true);
  }

  @override
  Future<List<PenaltyListItem>> myPenalties() async => const [];

  @override
  Future<List<SmsLogEntry>> mySmsLogs() async => const [];
}

void main() {
  testWidgets('simulates the selected payment method and marks the penalty paid', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({'app_locale': 'en'});
    final prefs = await SharedPreferences.getInstance();
    final repo = _FakePaymentRepository();
    const penalty = LookupPenalty(
      id: 'pen-1',
      referenceNumber: 'ET-TP-2026-000001',
      fullName: 'Abebe Kebede',
      licenceNumber: 'AA-100001',
      categoryNameEn: '6th Category',
      categoryNameAm: '6ኛ ምድብ',
      offenceNameEn: 'Violated a red traffic light',
      offenceNameAm: 'ቀይ መብራት ተላልፏል',
      amount: 500,
      penaltyDate: '2026-12-27',
      status: 'ISSUED',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          paymentRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: EfpTheme.light(),
          home: const PenaltyDetailsScreen(penalty: penalty),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final en = lookupAppLocalizations(const Locale('en'));
    await tester.ensureVisible(find.text(en.payWithChapa));
    await tester.tap(find.text(en.payWithChapa));
    await tester.pumpAndSettle();

    // The payment method sheet is shown after tapping Pay with Chapa.
    expect(find.text(en.selectPaymentMethod), findsOneWidget);
    expect(find.text('Telebirr'), findsOneWidget);
    expect(find.text('CBE Birr'), findsOneWidget);
    expect(find.text('M-Pesa'), findsOneWidget);
    expect(find.text('Ebirr'), findsOneWidget);

    // Select Telebirr. In simulation mode the payment then completes without
    // any more taps, and the server verify call settles the penalty.
    await tester.tap(find.text('Telebirr'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    expect(repo.initiatedPenaltyId, 'pen-1');
    expect(repo.verifyCalls, 1);
    expect(repo.verifiedTxRef, 'TX-SIM-123');
    expect(find.text(en.paymentSuccessTitle), findsOneWidget);
    expect(find.textContaining('is now paid'), findsOneWidget);
    expect(find.text('Telebirr'), findsWidgets);

    // Close the receipt dialog; the details page now shows the paid status.
    await tester.tap(find.text(en.done));
    await tester.pumpAndSettle();
    expect(find.text(en.statusPaid), findsOneWidget);
    expect(find.text('TX-SIM-123'), findsOneWidget);
    expect(find.text(en.payWithChapa), findsNothing);
  });
}
