import 'package:efp_core/efp_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../payment_methods.dart';
import '../providers.dart';
import 'penalty_details_screen.dart';

/// Public reference lookup tab. Works without an account.
class LookupTab extends ConsumerStatefulWidget {
  const LookupTab({super.key});

  @override
  ConsumerState<LookupTab> createState() => _LookupTabState();
}

class _LookupTabState extends ConsumerState<LookupTab> {
  final _controller = TextEditingController();
  bool _loading = false;
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _lookup() async {
    if (_loading) return;
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    FocusScope.of(context).unfocus();
    final reference = normalizeReferenceInput(_controller.text);
    if (reference.isEmpty) {
      setState(() => _errorText = l10n.validationRequired);
      return;
    }
    setState(() {
      _loading = true;
      _errorText = null;
    });
    try {
      final penalty = await ref.read(paymentRepositoryProvider).lookupPenalty(reference);
      if (!mounted) return;
      setState(() => _loading = false);
      if (penalty == null) {
        setState(() => _errorText = l10n.notFoundReference);
        return;
      }
      await navigator.push(MaterialPageRoute(builder: (_) => PenaltyDetailsScreen(penalty: penalty)));
      ref.invalidate(myPenaltiesProvider);
      ref.invalidate(mySmsLogsProvider);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorText = localizeError(l10n, error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(citizenAuthControllerProvider).profile;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        Text(l10n.lookupTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: EfpColors.ink, letterSpacing: -0.4)),
        const SizedBox(height: 6),
        Text(l10n.lookupHint, style: const TextStyle(fontSize: 13, color: EfpColors.muted, height: 1.4)),
        const SizedBox(height: 16),
        EfpCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _controller,
                enabled: !_loading,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.search,
                autocorrect: false,
                onSubmitted: (_) => _lookup(),
                onChanged: (_) {
                  if (_errorText != null) setState(() => _errorText = null);
                },
                style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w700, letterSpacing: 0.4, fontSize: 15),
                decoration: InputDecoration(
                  labelText: l10n.referenceNumber,
                  hintText: l10n.referenceHint,
                  hintStyle: const TextStyle(fontFamily: 'monospace', letterSpacing: 0.3, color: Color(0xFF94A3B8), fontWeight: FontWeight.w500),
                  prefixIcon: const Icon(Icons.receipt_long_outlined),
                ),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: EfpColors.dangerSoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: EfpColors.danger.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.error_outline_rounded, size: 19, color: Color(0xFF991B1B)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(_errorText!, style: const TextStyle(fontSize: 12.5, color: Color(0xFF991B1B), height: 1.35, fontWeight: FontWeight.w500)),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              FilledButton(
                onPressed: _loading ? null : _lookup,
                child: _loading
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white)),
                          const SizedBox(width: 10),
                          Text(l10n.lookingUp),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.search_rounded, size: 20),
                          const SizedBox(width: 8),
                          Text(l10n.lookupButton),
                        ],
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        EfpCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(color: EfpColors.successSoft, borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.payments_outlined, color: EfpColors.green, size: 18),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      l10n.payWithChapa,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: EfpColors.ink),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: paymentMethodOptions.map((method) => _MethodChip(method: method)).toList(),
              ),
            ],
          ),
        ),
        if (profile == null) ...[
          const SizedBox(height: 14),
          EfpCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded, size: 18, color: EfpColors.navy),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(l10n.accountGuestBody, style: const TextStyle(fontSize: 12, color: EfpColors.muted, height: 1.4)),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _MethodChip extends StatelessWidget {
  const _MethodChip({required this.method});

  final PaymentMethodOption method;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: method.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: method.color.withValues(alpha: 0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(method.icon, size: 15, color: method.color),
          const SizedBox(width: 5),
          Text(method.name, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: method.color)),
        ],
      ),
    );
  }
}
