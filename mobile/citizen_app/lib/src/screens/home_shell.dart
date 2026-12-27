import 'package:efp_core/efp_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';
import 'account_tab.dart';
import 'history_tab.dart';
import 'lookup_tab.dart';
import 'messages_tab.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;

  void _select(int index) {
    setState(() => _index = index);
    if (index == 1) ref.invalidate(myPenaltiesProvider);
    if (index == 2) ref.invalidate(mySmsLogsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(citizenAuthControllerProvider).profile;

    return Scaffold(
      body: Column(
        children: [
          _CitizenHeader(profile: profile),
          Expanded(
            child: IndexedStack(
              index: _index,
              children: const [
                LookupTab(),
                HistoryTab(),
                MessagesTab(),
                AccountTab(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.search_rounded),
            selectedIcon: const Icon(Icons.search_rounded),
            label: l10n.tabLookup,
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long_rounded),
            label: l10n.tabHistory,
          ),
          NavigationDestination(
            icon: const Icon(Icons.sms_outlined),
            selectedIcon: const Icon(Icons.sms_rounded),
            label: l10n.tabMessages,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: l10n.tabAccount,
          ),
        ],
      ),
    );
  }
}

class _CitizenHeader extends StatelessWidget {
  const _CitizenHeader({this.profile});

  final StaffProfile? profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = this.profile;
    return Container(
      decoration: const BoxDecoration(
        gradient: EfpColors.navyGreenGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 14, 16),
          child: Column(
            children: [
              Row(
                children: [
                  const EfpLogoBadge(size: 46, padding: 5, radius: 14),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.appName,
                          style: const TextStyle(color: Colors.white, fontSize: 17.5, fontWeight: FontWeight.w800, letterSpacing: -0.2),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          l10n.governmentName,
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.76), fontSize: 10.5, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  const LanguageToggle(onDark: true, compact: true),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const BrandStrip(width: 28, height: 3, radius: 2),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      profile == null ? l10n.citizenAuthHint : l10n.welcomeCitizen(profile.fullName),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.86), fontSize: 12, fontWeight: FontWeight.w500, height: 1.3),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
