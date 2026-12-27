import 'package:efp_core/efp_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'src/providers.dart';
import 'src/screens/home_shell.dart';
import 'src/screens/login_screen.dart';

class CitizenApp extends ConsumerWidget {
  const CitizenApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeControllerProvider);
    return MaterialApp(
      title: 'EFP Traffic',
      debugShowCheckedModeBanner: false,
      theme: EfpTheme.light(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const CitizenAuthGate(),
    );
  }
}

class CitizenAuthGate extends ConsumerWidget {
  const CitizenAuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(citizenAuthControllerProvider);
    final loginVisible = ref.watch(loginVisibleProvider);
    if (auth.initializing) return const _CitizenSplash();
    if (auth.profile == null && loginVisible) return const CitizenLoginScreen();
    return const HomeShell();
  }
}

class _CitizenSplash extends StatelessWidget {
  const _CitizenSplash();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: EfpColors.navyGreenGradient),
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
            ],
          ),
        ),
      ),
    );
  }
}
