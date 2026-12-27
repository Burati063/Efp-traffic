import 'package:efp_core/efp_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';
import '../widgets/sign_in_prompt.dart';

class AccountTab extends ConsumerWidget {
  const AccountTab({super.key});

  Future<void> _signOut(WidgetRef ref) async {
    ref.read(loginVisibleProvider.notifier).state = false;
    await ref.read(citizenAuthControllerProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(citizenAuthControllerProvider).profile;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        Text(l10n.accountTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: EfpColors.ink, letterSpacing: -0.4)),
        const SizedBox(height: 14),
        if (profile != null)
          EfpCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(gradient: EfpColors.navyGreenGradient, shape: BoxShape.circle),
                      child: Text(
                        _initials(profile.fullName),
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.accountSignedInAs, style: const TextStyle(fontSize: 11.5, color: EfpColors.muted, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text(profile.fullName, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: EfpColors.ink)),
                          if ((profile.phone ?? '').isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(localPhone(profile.phone!), style: const TextStyle(fontSize: 12.5, color: EfpColors.muted)),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: EfpColors.danger,
                    side: BorderSide(color: EfpColors.danger.withValues(alpha: 0.35)),
                  ),
                  onPressed: () => _signOut(ref),
                  icon: const Icon(Icons.logout_rounded, size: 20),
                  label: Text(l10n.logout),
                ),
              ],
            ),
          )
        else
          SignInPrompt(
            icon: Icons.person_outline_rounded,
            title: l10n.accountGuestTitle,
            body: l10n.accountGuestBody,
          ),
        const SizedBox(height: 14),
        EfpCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(color: EfpColors.navySoft, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.translate_rounded, color: EfpColors.navy, size: 20),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(l10n.accountLanguage, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: EfpColors.ink)),
              ),
              const LanguageToggle(),
            ],
          ),
        ),
        const SizedBox(height: 14),
        EfpCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Row(
                children: [
                  const EfpLogoBadge(size: 58, padding: 6, radius: 16, shadow: false),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.appName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: EfpColors.ink)),
                        const SizedBox(height: 2),
                        Text(l10n.governmentName, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: EfpColors.navy)),
                        const SizedBox(height: 3),
                        Text(l10n.appTagline, style: const TextStyle(fontSize: 11.5, color: EfpColors.muted)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const BrandStrip(height: 4, radius: 2),
              const SizedBox(height: 10),
              Text(
                'v1.0.0',
                style: TextStyle(fontSize: 11, color: EfpColors.muted.withValues(alpha: 0.9), fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((part) => part.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'.toUpperCase();
  }
}
