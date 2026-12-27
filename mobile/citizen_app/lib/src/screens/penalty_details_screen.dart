import 'package:efp_core/efp_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../payment_methods.dart';
import '../providers.dart';

class PenaltyDetailsScreen extends ConsumerStatefulWidget {
  const PenaltyDetailsScreen({super.key, required this.penalty});

  final LookupPenalty penalty;

  @override
  ConsumerState<PenaltyDetailsScreen> createState() => _PenaltyDetailsScreenState();
}

class _PenaltyDetailsScreenState extends ConsumerState<PenaltyDetailsScreen> {
  late LookupPenalty _penalty;
  bool _paying = false;
  bool _checking = false;
  String? _errorText;
  String? _pendingTxRef;
  String? _displayMethodName;

  @override
  void initState() {
    super.initState();
    _penalty = widget.penalty;
  }

  Future<PaymentMethodOption?> _chooseMethod(double amount) {
    final l10n = AppLocalizations.of(context);
    return showModalBottomSheet<PaymentMethodOption>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.selectPaymentMethod,
                style: const TextStyle(fontSize: 18.5, fontWeight: FontWeight.w800, color: EfpColors.ink),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.selectPaymentMethodForAmount(formatAmount(amount)),
                style: const TextStyle(fontSize: 13, color: EfpColors.muted),
              ),
              const SizedBox(height: 14),
              ...paymentMethodOptions.map(
                (method) => Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    clipBehavior: Clip.antiAlias,
                    child: Ink(
                      decoration: BoxDecoration(
                        color: method.background.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: method.color.withValues(alpha: 0.18)),
                      ),
                      child: InkWell(
                        onTap: () => Navigator.of(sheetContext).pop(method),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: method.color.withValues(alpha: 0.16)),
                                ),
                                child: Icon(method.icon, color: method.color, size: 21),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  method.name,
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: EfpColors.ink),
                                ),
                              ),
                              Icon(Icons.chevron_right_rounded, color: method.color, size: 22),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pay() async {
    if (_paying || _checking || !_penalty.isPayable) return;
    final l10n = AppLocalizations.of(context);
    final selected = await _chooseMethod(_penalty.amount);
    if (selected == null || !mounted) return;

    setState(() {
      _paying = true;
      _errorText = null;
      _displayMethodName = selected.name;
    });

    try {
      final initiated = await ref.read(paymentRepositoryProvider).initiateChapa(_penalty.id);
      if (!mounted) return;

      if (initiated.simulated) {
        await _runSimulation(initiated, selected);
        return;
      }

      _pendingTxRef = initiated.txRef;
      final checkoutUrl = initiated.checkoutUrl;
      if (checkoutUrl == null) {
        setState(() {
          _paying = false;
          _errorText = l10n.openCheckoutFailed;
        });
        return;
      }
      var opened = false;
      try {
        opened = await launchUrl(Uri.parse(checkoutUrl), mode: LaunchMode.externalApplication);
      } catch (_) {
        opened = false;
      }
      if (!mounted) return;
      setState(() {
        _paying = false;
        if (!opened) _errorText = l10n.openCheckoutFailed;
      });
      if (opened) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.completeInBrowser)));
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _paying = false;
        _errorText = localizeError(l10n, error);
      });
    }
  }

  /// Test mode: after the citizen picks Telebirr, CBE Birr, M-Pesa or Ebirr the
  /// simulated payment is completed automatically, then verified on the server.
  Future<void> _runSimulation(InitiatePaymentResult initiated, PaymentMethodOption method) async {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _SimulationProgressDialog(method: method, amount: initiated.amount),
    );

    VerifyPaymentResult? verified;
    Object? failure;
    try {
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      verified = await ref.read(paymentRepositoryProvider).verifyChapa(initiated.txRef);
    } catch (error) {
      failure = error;
    }
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
    if (failure != null || verified == null) {
      setState(() {
        _paying = false;
        _errorText = localizeError(l10n, failure ?? ApiException('CHAPA_VERIFY_FAILED'));
      });
      return;
    }
    if (verified.paid) {
      _applyPaid(verified, method.name);
      await _showSuccess(method.name);
      return;
    }
    setState(() {
      _paying = false;
      _pendingTxRef = initiated.txRef;
      _errorText = l10n.paymentPending;
    });
  }

  Future<void> _checkPayment() async {
    final txRef = _pendingTxRef;
    if (txRef == null || _checking) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _checking = true;
      _errorText = null;
    });
    try {
      final verified = await ref.read(paymentRepositoryProvider).verifyChapa(txRef);
      if (!mounted) return;
      if (verified.paid) {
        final methodName = _displayMethodName ?? 'Chapa';
        _applyPaid(verified, methodName);
        await _showSuccess(methodName);
        return;
      }
      setState(() {
        _checking = false;
        _errorText = l10n.paymentPending;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _checking = false;
        _errorText = localizeError(l10n, error);
      });
    }
  }

  void _applyPaid(VerifyPaymentResult verified, String methodName) {
    setState(() {
      _penalty = _penalty.copyWith(
        status: 'PAID',
        paymentMethod: 'CHAPA',
        paymentRef: verified.txRef,
        paidAt: DateTime.now(),
      );
      _displayMethodName = methodName;
      _paying = false;
      _checking = false;
      _pendingTxRef = null;
      _errorText = null;
    });
    ref.invalidate(myPenaltiesProvider);
    ref.invalidate(mySmsLogsProvider);
  }

  Future<void> _showSuccess(String methodName) async {
    final l10n = AppLocalizations.of(context);
    final txRef = _penalty.paymentRef ?? '';
    final paidAt = _penalty.paidAt;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.paymentSuccessTitle, textAlign: TextAlign.center),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: const BoxDecoration(gradient: EfpColors.greenGoldGradient, shape: BoxShape.circle),
                child: const Icon(Icons.check_rounded, color: Colors.white, size: 38),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.paymentSuccessBody(_penalty.referenceNumber),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13.5, color: EfpColors.ink, height: 1.4, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: EfpColors.navySoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: EfpColors.navy.withValues(alpha: 0.10)),
                ),
                child: Column(
                  children: [
                    _InfoRow(label: l10n.amountLabel, value: 'ETB ${formatAmount(_penalty.amount)}', bold: true),
                    const Divider(height: 18),
                    _InfoRow(label: l10n.methodLabel, value: methodName),
                    const Divider(height: 18),
                    _InfoRow(label: l10n.paidAtLabel, value: formatDateTimeDisplay(paidAt)),
                    const Divider(height: 18),
                    _InfoRow(label: l10n.receipt, value: txRef, mono: true),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(120, 44)),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.done),
          ),
        ],
      ),
    );
  }

  void _copyReference() {
    final l10n = AppLocalizations.of(context);
    Clipboard.setData(ClipboardData(text: _penalty.referenceNumber));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.copied)));
  }

  String _methodLabel(AppLocalizations l10n) {
    if (_penalty.paymentMethod == 'CASH') return l10n.paidCash;
    if (_displayMethodName != null) return _displayMethodName!;
    if (_penalty.paymentMethod == 'CHAPA') return l10n.paidOnline;
    return l10n.notAvailable;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final penalty = _penalty;
    final payable = penalty.isPayable;
    final paid = penalty.isPaid;
    final cancelled = penalty.status == 'CANCELLED';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.penaltyDetailsTitle),
        titleTextStyle: const TextStyle(color: EfpColors.ink, fontSize: 18.5, fontWeight: FontWeight.w800),
        actions: [
          IconButton(
            tooltip: l10n.copy,
            icon: const Icon(Icons.copy_rounded, size: 20),
            onPressed: _copyReference,
          ),
          const Padding(padding: EdgeInsets.only(right: 12), child: LanguageToggle(compact: true)),
        ],
      ),
      body: Column(
        children: [
          const BrandStrip(height: 4),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 30),
              children: [
                EfpCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        l10n.referenceNumber,
                        style: const TextStyle(fontSize: 11.5, color: EfpColors.muted, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      SelectableText(
                        penalty.referenceNumber,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: EfpColors.navy,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      StatusPill(status: penalty.status),
                      const SizedBox(height: 16),
                      _InfoRow(label: l10n.driverName, value: penalty.fullName),
                      const Divider(height: 18),
                      _InfoRow(label: l10n.licenceLabel, value: penalty.licenceNumber, mono: true),
                      const Divider(height: 18),
                      _InfoRow(label: l10n.categoryLabel, value: penalty.categoryFor(languageCode)),
                      const Divider(height: 18),
                      _InfoRow(label: l10n.offenceLabel, value: penalty.offenceFor(languageCode)),
                      const Divider(height: 18),
                      _InfoRow(label: l10n.penaltyDateLabel, value: formatDateOnly(parseDate(penalty.penaltyDate))),
                      const Divider(height: 18),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              l10n.amountDue,
                              style: const TextStyle(fontSize: 13, color: EfpColors.muted),
                            ),
                          ),
                          Text(
                            'ETB ${formatAmount(penalty.amount)}',
                            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: EfpColors.navy),
                          ),
                        ],
                      ),
                      if (paid) ...[
                        const Divider(height: 18),
                        _InfoRow(label: l10n.methodLabel, value: _methodLabel(l10n)),
                        const Divider(height: 18),
                        _InfoRow(label: l10n.paidAtLabel, value: formatDateTimeDisplay(penalty.paidAt)),
                        const Divider(height: 18),
                        _InfoRow(label: l10n.receipt, value: penalty.paymentRef ?? l10n.notAvailable, mono: true),
                      ],
                      if (penalty.notes != null && penalty.notes!.trim().isNotEmpty) ...[
                        const Divider(height: 18),
                        _InfoRow(label: l10n.notesLabel, value: penalty.notes!),
                      ],
                    ],
                  ),
                ),
                if (penalty.annexBActions.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  AnnexBWarningCard(actions: penalty.annexBActions),
                  const SizedBox(height: 8),
                  Text(
                    l10n.annexBNote,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 11.5, color: EfpColors.muted, height: 1.35),
                  ),
                ],
                if (cancelled) ...[
                  const SizedBox(height: 14),
                  _NoticeBanner(
                    icon: Icons.block_rounded,
                    text: l10n.errorPenaltyCancelled,
                    background: EfpColors.dangerSoft,
                    foreground: const Color(0xFF991B1B),
                  ),
                ],
                if (_errorText != null) ...[
                  const SizedBox(height: 14),
                  _NoticeBanner(
                    icon: Icons.error_outline_rounded,
                    text: _errorText!,
                    background: EfpColors.dangerSoft,
                    foreground: const Color(0xFF991B1B),
                  ),
                ],
                if (payable) ...[
                  const SizedBox(height: 14),
                  EfpCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(color: EfpColors.successSoft, borderRadius: BorderRadius.circular(11)),
                              child: const Icon(Icons.payments_outlined, color: EfpColors.green, size: 20),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                l10n.paymentMethodsHint,
                                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: EfpColors.ink),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (_pendingTxRef != null) ...[
                          FilledButton.icon(
                            onPressed: _checking ? null : _checkPayment,
                            icon: _checking
                                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white))
                                : const Icon(Icons.refresh_rounded, size: 20),
                            label: Text(_checking ? l10n.checkingPayment : l10n.checkPayment),
                          ),
                          const SizedBox(height: 9),
                          OutlinedButton.icon(
                            onPressed: _paying || _checking ? null : _pay,
                            icon: const Icon(Icons.payments_outlined, size: 20),
                            label: Text(l10n.payWithChapa),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.completeInBrowser,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 11.5, color: EfpColors.muted, height: 1.35),
                          ),
                        ] else
                          FilledButton.icon(
                            onPressed: _paying ? null : _pay,
                            icon: _paying
                                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white))
                                : const Icon(Icons.lock_outline_rounded, size: 19),
                            label: Text(_paying ? l10n.startingPayment : l10n.payWithChapa),
                          ),
                      ],
                    ),
                  ),
                ] else if (!cancelled && paid) ...[
                  const SizedBox(height: 14),
                  _NoticeBanner(
                    icon: Icons.verified_rounded,
                    text: l10n.noPaymentNeeded,
                    background: EfpColors.successSoft,
                    foreground: const Color(0xFF065F46),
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.bold = false, this.mono = false});

  final String label;
  final String value;
  final bool bold;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(fontSize: 13, color: EfpColors.muted)),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: mono ? 12 : (bold ? 14.5 : 13.5),
              fontFamily: mono ? 'monospace' : null,
              fontWeight: bold || mono ? FontWeight.w700 : FontWeight.w600,
              color: EfpColors.ink,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({required this.icon, required this.text, required this.background, required this.foreground});

  final IconData icon;
  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: foreground.withValues(alpha: 0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: foreground, size: 20),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: foreground, fontSize: 12.5, height: 1.35, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _SimulationProgressDialog extends StatelessWidget {
  const _SimulationProgressDialog({required this.method, required this.amount});

  final PaymentMethodOption method;
  final double amount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      child: AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: method.background,
                shape: BoxShape.circle,
                border: Border.all(color: method.color.withValues(alpha: 0.22)),
              ),
              child: Icon(method.icon, color: method.color, size: 34),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.simulatingPayment(method.name),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: EfpColors.ink, height: 1.3),
            ),
            const SizedBox(height: 5),
            Text(
              'ETB ${formatAmount(amount)}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: EfpColors.navy),
            ),
            const SizedBox(height: 18),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.4),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.simulatedPaymentNote,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11.5, color: EfpColors.muted, height: 1.35),
            ),
          ],
        ),
      ),
    );
  }
}
