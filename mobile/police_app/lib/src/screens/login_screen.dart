import 'package:efp_core/efp_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';

class PoliceLoginScreen extends ConsumerStatefulWidget {
  const PoliceLoginScreen({super.key});

  @override
  ConsumerState<PoliceLoginScreen> createState() => _PoliceLoginScreenState();
}

class _PoliceLoginScreenState extends ConsumerState<PoliceLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _policeIdController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _policeIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!SupabaseConfig.isConfigured) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    ref.read(policeAuthControllerProvider.notifier).signIn(
          policeId: _policeIdController.text,
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(policeAuthControllerProvider);
    final configured = SupabaseConfig.isConfigured;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: EfpColors.navyGreenGradient,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(34)),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 16, 22, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const EfpLogoBadge(size: 58, padding: 7, radius: 18),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.appName,
                                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.3),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  l10n.governmentName,
                                  style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontSize: 11.5, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                          const LanguageToggle(onDark: true, compact: true),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Text(
                        l10n.policeLoginTitle,
                        style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.6),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.policeLoginSubtitle,
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.80), fontSize: 14, height: 1.4),
                      ),
                      const SizedBox(height: 20),
                      const BrandStrip(height: 4, width: 72, radius: 2),
                    ],
                  ),
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -20),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                child: Column(
                  children: [
                    EfpCard(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!configured) ...[
                              _InlineMessage(
                                icon: Icons.settings_ethernet_rounded,
                                text: l10n.configMissing,
                                background: EfpColors.warningSoft,
                                foreground: const Color(0xFF92400E),
                              ),
                              const SizedBox(height: 14),
                            ],
                            if (auth.errorCode != null) ...[
                              _InlineMessage(
                                icon: Icons.error_outline_rounded,
                                text: localizeError(l10n, ApiException(auth.errorCode!)),
                                background: EfpColors.dangerSoft,
                                foreground: const Color(0xFF991B1B),
                              ),
                              const SizedBox(height: 14),
                            ],
                            TextFormField(
                              controller: _policeIdController,
                              enabled: !auth.loading,
                              textCapitalization: TextCapitalization.characters,
                              textInputAction: TextInputAction.next,
                              autocorrect: false,
                              decoration: InputDecoration(
                                labelText: l10n.policeId,
                                hintText: l10n.policeIdHint,
                                prefixIcon: const Icon(Icons.badge_outlined),
                              ),
                              validator: (value) => (value == null || value.trim().isEmpty) ? l10n.policeId : null,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _passwordController,
                              enabled: !auth.loading,
                              obscureText: _obscure,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _submit(),
                              decoration: InputDecoration(
                                labelText: l10n.password,
                                prefixIcon: const Icon(Icons.lock_outline_rounded),
                                suffixIcon: IconButton(
                                  tooltip: l10n.password,
                                  icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                                  onPressed: () => setState(() => _obscure = !_obscure),
                                ),
                              ),
                              validator: (value) => (value == null || value.isEmpty) ? l10n.password : null,
                            ),
                            const SizedBox(height: 20),
                            FilledButton(
                              onPressed: auth.loading || !configured ? null : _submit,
                              child: auth.loading
                                  ? Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(l10n.signingIn),
                                      ],
                                    )
                                  : Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.login_rounded, size: 20),
                                        const SizedBox(width: 8),
                                        Text(l10n.signInButton),
                                      ],
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.verified_user_outlined, size: 15, color: EfpColors.muted),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            l10n.policeLoginFooter,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: EfpColors.muted, fontSize: 11.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InlineMessage extends StatelessWidget {
  const _InlineMessage({
    required this.icon,
    required this.text,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: foreground.withValues(alpha: 0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: foreground, size: 19),
          const SizedBox(width: 9),
          Expanded(child: Text(text, style: TextStyle(color: foreground, fontSize: 12.5, height: 1.35, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}
