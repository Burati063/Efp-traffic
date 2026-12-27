import 'package:efp_core/efp_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'src/providers.dart';
import 'src/screens/home_screen.dart';
import 'src/screens/login_screen.dart';

class PoliceApp extends ConsumerWidget {
  const PoliceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeControllerProvider);
    return MaterialApp(
      title: 'EFP Police',
      debugShowCheckedModeBanner: false,
      theme: EfpTheme.light(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const PoliceAuthGate(),
    );
  }
}

class PoliceAuthGate extends ConsumerWidget {
  const PoliceAuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(policeAuthControllerProvider);
    if (auth.initializing) return const _PoliceSplash();
    final profile = auth.profile;
    if (profile == null) return const PoliceLoginScreen();
    return HomeScreen(profile: profile);
  }
}

class _PoliceSplash extends StatelessWidget {
  const _PoliceSplash();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: EfpColors.navyGradient),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const EfpLogoBadge(size: 104, padding: 12, radius: 28),
              const SizedBox(height: 22),
              Text(
                l10n.appName,
                style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.5),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.governmentName,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 28),
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.4, color: EfpColors.yellow),
              ),
              const SizedBox(height: 14),
              Text(l10n.loading, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12.5)),
            ],
          ),
        ),
      ),
    );
  }
}
