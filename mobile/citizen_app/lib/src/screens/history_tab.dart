import 'package:efp_core/efp_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../open_penalty.dart';
import '../providers.dart';
import '../widgets/sign_in_prompt.dart';

/// Penalties linked to the signed-in citizen's phone number.
class HistoryTab extends ConsumerWidget {
  const HistoryTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final profile = ref.watch(citizenAuthControllerProvider).profile;

    if (profile == null) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
        children: [
          Text(l10n.historyTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: EfpColors.ink, letterSpacing: -0.4)),
          const SizedBox(height: 14),
          SignInPrompt(
            icon: Icons.receipt_long_outlined,
            title: l10n.signInToSeeHistory,
            body: l10n.accountGuestBody,
          ),
        ],
      );
    }

    final penalties = ref.watch(myPenaltiesProvider);
    return RefreshIndicator(
      color: EfpColors.navy,
      onRefresh: () async {
        ref.invalidate(myPenaltiesProvider);
        try {
          await ref.read(myPenaltiesProvider.future);
        } catch (_) {
          // The error card below shows the failure.
        }
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
        children: [
          Text(l10n.historyTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: EfpColors.ink, letterSpacing: -0.4)),
          const SizedBox(height: 14),
          penalties.when(
            loading: () => const EfpCard(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2.4)),
            ),
            error: (error, _) => EfpCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  const Icon(Icons.cloud_off_rounded, color: EfpColors.muted, size: 30),
                  const SizedBox(height: 8),
                  Text(localizeError(l10n, error), textAlign: TextAlign.center, style: const TextStyle(color: EfpColors.muted, fontSize: 13)),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: () => ref.invalidate(myPenaltiesProvider),
                    icon: const Icon(Icons.refresh_rounded, size: 19),
                    label: Text(l10n.retry),
                  ),
                ],
              ),
            ),
            data: (items) {
              if (items.isEmpty) {
                return EfpCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: const BoxDecoration(color: EfpColors.navySoft, shape: BoxShape.circle),
                        child: const Icon(Icons.receipt_long_rounded, color: EfpColors.navy, size: 28),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.paymentHistoryEmpty,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: EfpColors.ink),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        l10n.noPenalties,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12.5, color: EfpColors.muted, height: 1.4),
                      ),
                    ],
                  ),
                );
              }
              final unpaid = items.where((item) => item.status == 'ISSUED').toList();
              final outstanding = unpaid.fold<double>(0, (sum, item) => sum + item.amount);
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryTile(
                          icon: Icons.pending_actions_rounded,
                          label: l10n.unpaidCount(unpaid.length),
                          color: EfpColors.warning,
                          background: EfpColors.warningSoft,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SummaryTile(
                          icon: Icons.account_balance_wallet_outlined,
                          label: l10n.myOutstanding(formatAmount(outstanding)),
                          color: EfpColors.navy,
                          background: EfpColors.navySoft,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...items.map(
                    (item) => _HistoryCard(
                      item: item,
                      languageCode: languageCode,
                      onTap: () => openPenaltyByReference(context, ref, item.referenceNumber),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({required this.icon, required this.label, required this.color, required this.background});

  final IconData icon;
  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.16)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 19),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: color, height: 1.25),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.item, required this.languageCode, required this.onTap});

  final PenaltyListItem item;
  final String languageCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EfpCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.referenceNumber,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: EfpColors.navy,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.offenceFor(languageCode),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: EfpColors.ink, height: 1.3),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'ETB ${formatAmount(item.amount)}',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: EfpColors.ink),
                  ),
                  const SizedBox(height: 6),
                  StatusPill(status: item.status, dense: true),
                ],
              ),
            ],
          ),
          if (item.annexBActions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.warning_amber_rounded, size: 15, color: EfpColors.danger),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    item.annexBActions.first.descriptionFor(languageCode),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: EfpColors.danger, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.event_outlined, size: 14, color: EfpColors.muted),
              const SizedBox(width: 5),
              Text(
                formatDateOnly(parseDate(item.penaltyDate)),
                style: const TextStyle(fontSize: 11.5, color: EfpColors.muted),
              ),
              const Spacer(),
              Text(
                item.isIssuedStatus ? l10n.payNow : l10n.viewDetails,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: EfpColors.green),
              ),
              const SizedBox(width: 2),
              const Icon(Icons.chevron_right_rounded, size: 17, color: EfpColors.green),
            ],
          ),
        ],
      ),
    );
  }
}

extension on PenaltyListItem {
  bool get isIssuedStatus => status == 'ISSUED';
}
