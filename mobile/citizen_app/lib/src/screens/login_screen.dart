import 'package:efp_core/efp_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';

class CitizenLoginScreen extends ConsumerStatefulWidget {
  const CitizenLoginScreen({super.key});

  @override
  ConsumerState<CitizenLoginScreen> createState() => _CitizenLoginScreenState();
}

class _CitizenLoginScreenState extends ConsumerState<CitizenLoginScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _registerMode = false;
  bool _obscure = true;
  String? _localError;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _switchMode(bool register) {
    if (_registerMode == register) return;
    setState(() {
      _registerMode = register;
      _localError = null;
    });
    ref.read(citizenAuthControllerProvider.notifier).clearError();
  }

  Future<void> _submit() async {
    if (!SupabaseConfig.isConfigured) return;
    final l10n = AppLocalizations.of(context);
    FocusScope.of(context).unfocus();
    setState(() => _localError = null);
    final notifier = ref.read(citizenAuthControllerProvider.notifier);

    if (_registerMode) {
      if (_nameController.text.trim().isEmpty) {
        setState(() => _localError = l10n.validationRequired);
        return;
      }
      if (!isValidEthiopianPhone(_phoneController.text)) {
        setState(() => _localError = l10n.validationPhone);
        return;
      }
      if (_passwordController.text.length < 8) {
        setState(() => _localError = l10n.passwordMin);
        return;
      }
      final languageCode = ref.read(localeControllerProvider).languageCode;
      await notifier.register(
        fullName: _nameController.text,
        phone: _phoneController.text,
        password: _passwordController.text,
        preferredLanguage: languageCode == 'am' ? 'am' : 'en',
      );
    } else {
      if (_phoneController.text.trim().isEmpty || _passwordController.text.isEmpty) {
        setState(() => _localError = l10n.validationRequired);
        return;
      }
      await notifier.signIn(phone: _phoneController.text, password: _passwordController.text);
    }

    if (!mounted) return;
    if (ref.read(citizenAuthControllerProvider).profile != null) {
      ref.read(loginVisibleProvider.notifier).state = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(citizenAuthControllerProvider);
    final configured = SupabaseConfig.isConfigured;
    final errorText = _localError ?? (auth.errorCode != null ? localizeError(l10n, ApiException(auth.errorCode!)) : null);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.back,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => ref.read(loginVisibleProvider.notifier).state = false,
        ),
        actions: const [
          Padding(padding: EdgeInsets.only(right: 14), child: LanguageToggle(compact: true)),
        ],
      ),
      body: Column(
        children: [
          const BrandStrip(height: 4),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
                  decoration: BoxDecoration(
                    gradient: EfpColors.navyGreenGradient,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: EfpColors.navyDark.withValues(alpha: 0.16), blurRadius: 22, offset: const Offset(0, 10))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const EfpLogoBadge(size: 54, padding: 6, radius: 16),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l10n.appName, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
                                const SizedBox(height: 2),
                                Text(l10n.governmentName, style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontSize: 11.5, fontWeight: FontWeight.w500)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(l10n.citizenLoginTitle, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.4)),
                      const SizedBox(height: 6),
                      Text(l10n.citizenLoginSubtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.82), fontSize: 13, height: 1.4)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                EfpCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(color: const Color(0xFFEEF2F7), borderRadius: BorderRadius.circular(14)),
                        child: Row(
                          children: [
                            Expanded(child: _ModeTab(label: l10n.citizenSignInTab, selected: !_registerMode, onTap: () => _switchMode(false))),
                            Expanded(child: _ModeTab(label: l10n.citizenRegisterTab, selected: _registerMode, onTap: () => _switchMode(true))),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (!configured) ...[
                        _MessageBanner(
                          icon: Icons.settings_ethernet_rounded,
                          text: l10n.configMissing,
                          background: EfpColors.warningSoft,
                          foreground: const Color(0xFF92400E),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (errorText != null) ...[
                        _MessageBanner(
                          icon: Icons.error_outline_rounded,
                          text: errorText,
                          background: EfpColors.dangerSoft,
                          foreground: const Color(0xFF991B1B),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (_registerMode) ...[
                        TextField(
                          controller: _nameController,
                          enabled: !auth.loading,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: l10n.fullName,
                            prefixIcon: const Icon(Icons.person_outline_rounded),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextField(
                        controller: _phoneController,
                        enabled: !auth.loading,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: l10n.phoneNumber,
                          hintText: l10n.phoneHint,
                          prefixIcon: const Icon(Icons.phone_iphone_rounded),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _passwordController,
                        enabled: !auth.loading,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          labelText: l10n.password,
                          helperText: _registerMode ? l10n.passwordMin : null,
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            tooltip: l10n.password,
                            icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      FilledButton(
                        onPressed: auth.loading || !configured ? null : _submit,
                        child: auth.loading
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white)),
                                  const SizedBox(width: 10),
                                  Text(_registerMode ? l10n.registering : l10n.signingIn),
                                ],
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(_registerMode ? Icons.person_add_alt_1_rounded : Icons.login_rounded, size: 20),
                                  const SizedBox(width: 8),
                                  Text(_registerMode ? l10n.registerButton : l10n.signInButton),
                                ],
                              ),
                      ),
                      const SizedBox(height: 6),
                      Center(
                        child: TextButton(
                          onPressed: auth.loading ? null : () => _switchMode(!_registerMode),
                          child: Text(_registerMode ? l10n.haveAccountPrompt : l10n.createAccountPrompt),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1),
                      child: Icon(Icons.info_outline_rounded, size: 16, color: EfpColors.muted),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(l10n.citizenAuthHint, style: const TextStyle(fontSize: 12, color: EfpColors.muted, height: 1.4)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? EfpColors.navy : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: selected ? Colors.white : EfpColors.muted,
            fontWeight: FontWeight.w700,
            fontSize: 13.5,
          ),
        ),
      ),
    );
  }
}

class _MessageBanner extends StatelessWidget {
  const _MessageBanner({required this.icon, required this.text, required this.background, required this.foreground});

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
