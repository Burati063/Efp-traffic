import 'package:efp_core/efp_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _LocaleProbeApp extends ConsumerWidget {
  const _LocaleProbeApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeControllerProvider);
    return MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: Builder(
          builder: (context) => Column(
            children: [
              Text(AppLocalizations.of(context).policeLoginTitle),
              const LanguageToggle(),
            ],
          ),
        ),
      ),
    );
  }
}

void main() {
  testWidgets('switches the police UI between English and Amharic', (tester) async {
    SharedPreferences.setMockInitialValues({'app_locale': 'en'});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const _LocaleProbeApp(),
      ),
    );
    await tester.pumpAndSettle();

    final en = lookupAppLocalizations(const Locale('en'));
    final am = lookupAppLocalizations(const Locale('am'));
    expect(find.text(en.policeLoginTitle), findsOneWidget);

    await tester.tap(find.text('አማ'));
    await tester.pumpAndSettle();
    expect(find.text(am.policeLoginTitle), findsOneWidget);
    expect(prefs.getString('app_locale'), 'am');
  });
}
