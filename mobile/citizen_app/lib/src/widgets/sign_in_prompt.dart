import 'package:efp_core/efp_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';

/// Shown in "My penalties" and "Messages" for guests. Reference lookup is
/// public, but history and SMS logs require the citizen account.
class SignInPrompt extends ConsumerWidget {
  const SignInPrompt({super.key, required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return EfpCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(color: EfpColors.navySoft, shape: BoxShape.circle),
            child: Icon(icon, color: EfpColors.navy, size: 28),
          ),
          const SizedBox(height: 14),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: EfpColors.ink)),
          const SizedBox(height: 6),
          Text(body, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: EfpColors.muted, height: 1.4)),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => ref.read(loginVisibleProvider.notifier).state = true,
            icon: const Icon(Icons.login_rounded, size: 20),
            label: Text(l10n.signInButton),
          ),
        ],
      ),
    );
  }
}
