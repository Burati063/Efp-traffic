import 'package:efp_core/efp_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:police_app/src/providers.dart';
import 'package:police_app/src/screens/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _catalogue = CatalogueData(
  categories: [
    PenaltyCategory(
      id: 'cat-1',
      categoryNumber: 1,
      nameEn: 'Light violations',
      nameAm: 'ቀላል ጥሰቶች',
      defaultAmount: 200,
      minAmount: 100,
      maxAmount: 500,
      demeritPoints: 1,
      isGrave: false,
      isActive: true,
    ),
  ],
  offences: [
    PenaltyOffence(
      id: 'off-1',
      categoryId: 'cat-1',
      offenceCode: 'L1',
      nameEn: 'Speeding',
      nameAm: 'ከፍተኛ ፍጥነት',
      defaultAmount: 200,
      isAnnexB: false,
      isActive: true,
      sortOrder: 1,
    ),
  ],
);

const _profile = StaffProfile(
  id: 'officer-1',
  role: 'officer',
  fullName: 'Officer Test',
  policeId: 'FP-001',
);

Future<void> _pumpHome(WidgetTester tester, {Size size = const Size(800, 2200)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'app_locale': 'en'});
  final prefs = await SharedPreferences.getInstance();
  final client = SupabaseClient(
    'https://example.supabase.co',
    'test-anon-key',
    authOptions: const AuthClientOptions(autoRefreshToken: false),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        supabaseClientProvider.overrideWithValue(client),
        recentPenaltiesProvider.overrideWith((ref) async => <PenaltyListItem>[]),
        catalogueProvider.overrideWith((ref) async => _catalogue),
      ],
      child: MaterialApp(
        theme: EfpTheme.light(),
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const HomeScreen(profile: _profile),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('home screen shows the penalty actions and stat tiles', (tester) async {
    await _pumpHome(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Issued today'), findsOneWidget);
    expect(find.text('New penalty'), findsOneWidget);
    expect(find.text('Find driver'), findsOneWidget);
  });

  testWidgets('New penalty action opens the penalty form', (tester) async {
    await _pumpHome(tester);
    await tester.tap(find.text('New penalty'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Licence number'), findsOneWidget);
    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Phone'), findsOneWidget);
    expect(find.text('Category'), findsOneWidget);
    expect(find.text('Offence'), findsOneWidget);
    expect(find.text('Issue penalty'), findsOneWidget);
  });

  testWidgets('Find driver action opens the driver search', (tester) async {
    await _pumpHome(tester);
    await tester.tap(find.text('Find driver'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Find driver'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('actions and form work on a small phone screen', (tester) async {
    await _pumpHome(tester, size: const Size(360, 640));
    expect(tester.takeException(), isNull);
    expect(find.text('New penalty'), findsOneWidget);
    expect(find.text('Find driver'), findsOneWidget);
    await tester.tap(find.text('New penalty'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Licence number'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Find driver'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(TextField), findsOneWidget);
  });
}
