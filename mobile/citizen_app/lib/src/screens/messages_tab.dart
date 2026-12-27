import 'package:efp_core/efp_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../open_penalty.dart';
import '../providers.dart';
import '../widgets/sign_in_prompt.dart';

/// SMS inbox. In simulation mode the server writes each simulated SMS to
/// sms_logs, so the citizen sees the same message that would be delivered.
class MessagesTab extends ConsumerWidget {
  const MessagesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(citizenAuthControllerProvider).profile;

    if (profile == null) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
        children: [
          Text(l10n.messagesTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: EfpColors.ink, letterSpacing: -0.4)),
          const SizedBox(height: 6),
          Text(l10n.messagesHint, style: const TextStyle(fontSize: 13, color: EfpColors.muted, height: 1.4)),
          const SizedBox(height: 14),
          SignInPrompt(
            icon: Icons.sms_outlined,
            title: l10n.signInToSeeHistory,
            body: l10n.accountGuestBody,
          ),
        ],
      );
    }

    final logs = ref.watch(mySmsLogsProvider);
    return RefreshIndicator(
      color: EfpColors.navy,
      onRefresh: () async {
        ref.invalidate(mySmsLogsProvider);
        try {
          await ref.read(mySmsLogsProvider.future);
        } catch (_) {
          // The error card below shows the failure.
        }
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
        children: [
          Text(l10n.messagesTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: EfpColors.ink, letterSpacing: -0.4)),
          const SizedBox(height: 6),
          Text(l10n.messagesHint, style: const TextStyle(fontSize: 12.5, color: EfpColors.muted, height: 1.4)),
          const SizedBox(height: 14),
          logs.when(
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
                    onPressed: () => ref.invalidate(mySmsLogsProvider),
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
                        child: const Icon(Icons.mark_email_unread_outlined, color: EfpColors.navy, size: 28),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.noMessages,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: EfpColors.ink),
                      ),
                    ],
                  ),
                );
              }
              return Column(
                children: items
                    .map(
                      (entry) => _MessageCard(
                        entry: entry,
                        onOpenPenalty: entry.penaltyReference == null
                            ? null
                            : () => openPenaltyByReference(context, ref, entry.penaltyReference!),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.entry, this.onOpenPenalty});

  final SmsLogEntry entry;
  final VoidCallback? onOpenPenalty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isSimulated = entry.status == 'simulated' || entry.provider == 'simulation';
    final sentAt = entry.sentAt ?? entry.createdAt;
    return EfpCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: isSimulated ? EfpColors.goldSoft : EfpColors.navySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.sms_rounded,
                  color: isSimulated ? const Color(0xFF92400E) : EfpColors.navy,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entry.phone, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: EfpColors.ink)),
                    const SizedBox(height: 2),
                    Text(formatDateTimeDisplay(sentAt), style: const TextStyle(fontSize: 11.5, color: EfpColors.muted)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusPill(status: entry.status.isEmpty ? 'sent' : entry.status, dense: true),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: EfpColors.border),
            ),
            child: Text(
              entry.message,
              style: const TextStyle(fontSize: 13, color: EfpColors.ink, height: 1.5),
            ),
          ),
          if (entry.penaltyReference != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    entry.penaltyReference!,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: EfpColors.navy,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                if (onOpenPenalty != null)
                  TextButton.icon(
                    onPressed: onOpenPenalty,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: const Size(0, 34),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.receipt_long_rounded, size: 17),
                    label: Text(l10n.viewDetails, style: const TextStyle(fontSize: 12.5)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
