import 'package:efp_core/efp_core.dart';
import 'package:flutter/material.dart';

import '../pending_penalties_controller.dart';
import 'penalty_form_screen.dart';

/// Shows the result of issuing a penalty: either sent and SMS-triggered, or
/// saved safely in the offline queue for later sync.
class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.outcome});

  final SubmissionOutcome outcome;

  void _issueAnother(BuildContext context) {
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const PenaltyFormScreen()));
  }

  void _backHome(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final issued = outcome.result;
    final queued = outcome.pending;

    return Scaffold(
      appBar: AppBar(
        title: Text(issued != null ? l10n.penaltyIssuedTitle : l10n.queuedTitle),
        titleTextStyle: const TextStyle(color: EfpColors.ink, fontSize: 18.5, fontWeight: FontWeight.w800),
      ),
      body: Column(
        children: [
          const BrandStrip(height: 4),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 30),
              children: [
                Center(
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      gradient: issued != null ? EfpColors.greenGoldGradient : EfpColors.navyGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (issued != null ? EfpColors.green : EfpColors.navy).withValues(alpha: 0.25),
                          blurRadius: 22,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Icon(
                      issued != null ? Icons.check_rounded : Icons.cloud_upload_rounded,
                      color: Colors.white,
                      size: 42,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  issued != null ? l10n.penaltyIssuedTitle : l10n.queuedTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: EfpColors.ink, letterSpacing: -0.3),
                ),
                const SizedBox(height: 7),
                Text(
                  issued != null ? l10n.penaltyIssuedBody(issued.penalty.referenceNumber) : l10n.queuedBody,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13.5, color: EfpColors.muted, height: 1.45),
                ),
                const SizedBox(height: 20),

                if (issued != null) ...[
                  EfpCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          decoration: BoxDecoration(
                            color: EfpColors.navySoft,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: EfpColors.navy.withValues(alpha: 0.10)),
                          ),
                          child: Column(
                            children: [
                              Text(l10n.referenceNumber, style: const TextStyle(fontSize: 11.5, color: EfpColors.muted, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              SelectableText(
                                issued.penalty.referenceNumber,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontFamily: 'monospace', fontSize: 20, fontWeight: FontWeight.w800, color: EfpColors.navy, letterSpacing: 0.6),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _DetailRow(label: l10n.driverLabel, value: issued.driver?.fullName ?? queued?.draft.fullName ?? '—'),
                        const Divider(height: 20),
                        _DetailRow(label: l10n.amountLabel, value: 'ETB ${formatAmount(issued.penalty.amount)}', bold: true),
                        const Divider(height: 20),
                        Row(
                          children: [
                            Expanded(child: Text(l10n.smsStatus, style: const TextStyle(fontSize: 13, color: EfpColors.muted))),
                            StatusPill(status: outcome.sms?.status ?? 'failed', dense: true),
                          ],
                        ),
                        if (outcome.sms?.isFailure == true) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: EfpColors.warningSoft, borderRadius: BorderRadius.circular(10)),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF92400E)),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Text(
                                    localizeError(l10n, ApiException(outcome.sms?.error ?? 'SMS_SEND_FAILED')),
                                    style: const TextStyle(fontSize: 11.5, color: Color(0xFF92400E), height: 1.35),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (issued.penalty.annexBActions.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    AnnexBWarningCard(actions: issued.penalty.annexBActions),
                  ],
                ] else if (queued != null) ...[
                  EfpCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _DetailRow(label: l10n.driverLabel, value: queued.draft.fullName),
                        const Divider(height: 20),
                        _DetailRow(label: l10n.amountLabel, value: 'ETB ${formatAmount(queued.draft.amount)}', bold: true),
                        const Divider(height: 20),
                        _DetailRow(label: l10n.licenceNumber, value: queued.draft.licenceNumber),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: EfpColors.navySoft, borderRadius: BorderRadius.circular(14)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.info_outline_rounded, size: 18, color: EfpColors.navy),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(l10n.offlineQueuedNotice, style: const TextStyle(fontSize: 12.5, color: EfpColors.navy, height: 1.4)),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: () => _issueAnother(context),
                  icon: const Icon(Icons.add_rounded, size: 21),
                  label: Text(l10n.issueAnother),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => _backHome(context),
                  icon: const Icon(Icons.home_outlined, size: 20),
                  label: Text(l10n.backToHome),
                ),
                if (issued != null) ...[
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      l10n.annexBNote,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 11, color: EfpColors.muted, height: 1.35),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value, this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 13, color: EfpColors.muted))),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(fontSize: bold ? 15 : 13.5, fontWeight: bold ? FontWeight.w800 : FontWeight.w600, color: EfpColors.ink),
          ),
        ),
      ],
    );
  }
}
