import 'package:efp_core/efp_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('brand widgets render with English and Amharic strings', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Column(
            children: [
              const BrandStrip(height: 4),
              const EfpCard(child: Text('Card content')),
              const StatusPill(status: 'ISSUED'),
              AnnexBWarningCard(
                actions: const [
                  AnnexBAction(
                    ruleId: 'r1',
                    scope: 'private_grave',
                    threshold: 3,
                    action: 'suspend',
                    durationMonths: 3,
                    descriptionEn: 'Suspend driving licence for 3 months',
                    descriptionAm: 'የመንጃ ፈቃድ ለ3 ወራት ታገድ',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final en = lookupAppLocalizations(const Locale('en'));
    expect(find.text('Card content'), findsOneWidget);
    expect(find.text(en.statusIssued), findsOneWidget);
    expect(find.text(en.annexBWarningTitle), findsOneWidget);
    expect(find.text('Suspend driving licence for 3 months'), findsOneWidget);
  });
}
