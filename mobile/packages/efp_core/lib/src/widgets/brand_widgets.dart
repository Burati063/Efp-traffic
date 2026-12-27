import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';
import '../models.dart';
import '../providers.dart';
import '../theme.dart';

/// Official EFP crest inside a white rounded badge. Loaded from the shared core
/// package assets so both apps and tests use the same file.
class EfpLogoBadge extends StatelessWidget {
  const EfpLogoBadge({super.key, this.size = 64, this.padding = 8, this.radius = 20, this.shadow = true});

  final double size;
  final double padding;
  final double radius;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.6)),
        boxShadow: shadow
            ? [BoxShadow(color: EfpColors.navyDark.withValues(alpha: 0.20), blurRadius: 18, offset: const Offset(0, 8))]
            : null,
      ),
      child: Image.asset(
        'assets/images/efp_logo.png',
        package: 'efp_core',
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Icon(Icons.shield_outlined, color: EfpColors.navy),
      ),
    );
  }
}

/// Thin Ethiopian green–yellow–red strip.
class BrandStrip extends StatelessWidget {
  const BrandStrip({super.key, this.height = 5, this.radius = 0, this.width});

  final double height;
  final double radius;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      height: height,
      decoration: BoxDecoration(
        gradient: EfpColors.brandGradient,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// EN | አማ language switch used across both apps.
class LanguageToggle extends ConsumerWidget {
  const LanguageToggle({super.key, this.onDark = false, this.compact = false});

  final bool onDark;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(localeControllerProvider).languageCode;
    final l10n = AppLocalizations.of(context);
    final selectedBg = onDark ? Colors.white : EfpColors.navy;
    final selectedFg = onDark ? EfpColors.navy : Colors.white;
    final unselectedFg = onDark ? Colors.white.withValues(alpha: 0.8) : EfpColors.muted;

    Widget option(String code, String label) {
      final selected = current == code;
      return Semantics(
        button: true,
        selected: selected,
        label: code == 'en' ? l10n.english : l10n.amharic,
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: selected ? null : () => ref.read(localeControllerProvider.notifier).setLocale(code),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: EdgeInsets.symmetric(horizontal: compact ? 9 : 12, vertical: compact ? 5 : 7),
            decoration: BoxDecoration(
              color: selected ? selectedBg : Colors.transparent,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: selected ? selectedFg : unselectedFg,
                fontSize: compact ? 11.5 : 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: onDark ? Colors.white.withValues(alpha: 0.14) : const Color(0xFFEEF2F7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: onDark ? Colors.white.withValues(alpha: 0.12) : EfpColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [option('en', 'EN'), const SizedBox(width: 2), option('am', 'አማ')],
      ),
    );
  }
}

String statusText(AppLocalizations l10n, String status) {
  switch (status) {
    case 'ISSUED':
      return l10n.statusIssued;
    case 'PAID':
      return l10n.statusPaid;
    case 'PAID_PHYSICAL':
      return l10n.statusPaidPhysical;
    case 'CANCELLED':
      return l10n.statusCancelled;
    case 'simulated':
      return l10n.smsSimulated;
    case 'sent':
      return l10n.smsSent;
    case 'failed':
      return l10n.smsFailed;
    default:
      return status;
  }
}

/// Small rounded status label with a coloured dot.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status, this.label, this.dense = false});

  final String status;
  final String? label;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Color bg;
    final Color fg;
    switch (status) {
      case 'PAID':
      case 'PAID_PHYSICAL':
      case 'sent':
        bg = EfpColors.successSoft;
        fg = EfpColors.success;
      case 'ISSUED':
      case 'PENDING':
      case 'pending':
        bg = EfpColors.warningSoft;
        fg = EfpColors.warning;
      case 'CANCELLED':
      case 'failed':
      case 'FAILED':
        bg = EfpColors.dangerSoft;
        fg = EfpColors.danger;
      case 'simulated':
        bg = EfpColors.goldSoft;
        fg = const Color(0xFF92400E);
      default:
        bg = const Color(0xFFF1F5F9);
        fg = EfpColors.muted;
    }
    final text = label ?? statusText(l10n, status);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: dense ? 8 : 10, vertical: dense ? 4 : 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: fg.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 6, decoration: BoxDecoration(color: fg, shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Text(text, style: TextStyle(color: fg, fontSize: dense ? 10.5 : 11.5, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

/// White rounded card with the app's standard border and soft shadow.
class EfpCard extends StatelessWidget {
  const EfpCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.margin, this.onTap});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    final decorated = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: EfpColors.border),
        boxShadow: [
          BoxShadow(color: EfpColors.navyDark.withValues(alpha: 0.05), blurRadius: 18, offset: const Offset(0, 8)),
        ],
      ),
      child: onTap == null
          ? content
          : Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              clipBehavior: Clip.antiAlias,
              child: InkWell(onTap: onTap, child: content),
            ),
    );
    return decorated;
  }
}

/// Red warning shown to the officer (and optionally the driver) when an
/// Annex B licence-action threshold is reached.
class AnnexBWarningCard extends StatelessWidget {
  const AnnexBWarningCard({super.key, required this.actions, this.showHeader = true});

  final List<AnnexBAction> actions;
  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: EfpColors.dangerSoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: EfpColors.danger.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showHeader) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: EfpColors.danger.withValues(alpha: 0.12), shape: BoxShape.circle),
                  child: const Icon(Icons.warning_amber_rounded, color: EfpColors.danger, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.annexBWarningTitle, style: const TextStyle(color: Color(0xFF991B1B), fontWeight: FontWeight.w800, fontSize: 15)),
                      const SizedBox(height: 3),
                      Text(l10n.annexBWarningBody, style: const TextStyle(color: Color(0xFFB91C1C), fontSize: 12.5, height: 1.35)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          ...actions.map(
            (action) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 3),
                    child: Icon(Icons.gavel_rounded, size: 15, color: EfpColors.danger),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      action.descriptionFor(languageCode),
                      style: const TextStyle(color: Color(0xFF7F1D1D), fontSize: 13, fontWeight: FontWeight.w600, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
