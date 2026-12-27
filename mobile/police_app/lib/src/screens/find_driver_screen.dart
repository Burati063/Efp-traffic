import 'dart:async';

import 'package:efp_core/efp_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'penalty_form_screen.dart';

class FindDriverScreen extends ConsumerStatefulWidget {
  const FindDriverScreen({super.key});

  @override
  ConsumerState<FindDriverScreen> createState() => _FindDriverScreenState();
}

class _FindDriverScreenState extends ConsumerState<FindDriverScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  List<Driver> _results = const [];
  bool _loading = false;
  bool _searched = false;
  bool _tooShort = false;
  String? _errorText;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    final term = value.trim();
    if (term.length < 2) {
      setState(() {
        _tooShort = term.length == 1;
        _results = const [];
        _searched = false;
        _errorText = null;
        _loading = false;
      });
      return;
    }
    setState(() => _tooShort = false);
    _debounce = Timer(const Duration(milliseconds: 450), () => _search(term));
  }

  Future<void> _search(String raw, {bool dismissKeyboard = false}) async {
    _debounce?.cancel();
    final term = raw.trim();
    if (term.length < 2) {
      setState(() => _tooShort = term.length == 1);
      return;
    }
    // Only close the keyboard when the officer taps search or sends the
    // keyboard action. Typing must not lose focus on the debounce timer.
    if (dismissKeyboard) FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _searched = true;
      _errorText = null;
    });
    try {
      final results = await ref.read(penaltyRepositoryProvider).searchDrivers(term);
      if (!mounted) return;
      setState(() {
        _results = results;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      setState(() {
        _loading = false;
        _results = const [];
        _errorText = localizeError(l10n, error);
      });
    }
  }

  void _useDriver(Driver driver) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => PenaltyFormScreen(initialDriver: driver, autoMode: true)),
    );
  }

  void _openManual() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const PenaltyFormScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.findDriverTitle),
        titleTextStyle: const TextStyle(color: EfpColors.ink, fontSize: 18.5, fontWeight: FontWeight.w800),
      ),
      body: Column(
        children: [
          const BrandStrip(height: 4),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    textCapitalization: TextCapitalization.words,
                    onChanged: _onChanged,
                    onSubmitted: (value) => _search(value, dismissKeyboard: true),
                    decoration: InputDecoration(
                      hintText: l10n.searchDrivers,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _controller.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: l10n.cancel,
                              icon: const Icon(Icons.close_rounded, size: 20),
                              onPressed: () {
                                _controller.clear();
                                _onChanged('');
                              },
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(52, 52),
                    padding: const EdgeInsets.all(14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _loading ? null : () => _search(_controller.text, dismissKeyboard: true),
                  child: const Icon(Icons.search_rounded, size: 22),
                ),
              ],
            ),
          ),
          if (_tooShort)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(l10n.searchMinChars, style: const TextStyle(color: EfpColors.muted, fontSize: 12)),
              ),
            ),
          if (_loading) const Padding(padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: LinearProgressIndicator(minHeight: 2.5)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                if (_errorText != null) ...[
                  _Banner(
                    icon: Icons.cloud_off_rounded,
                    text: _errorText!,
                    background: EfpColors.dangerSoft,
                    foreground: const Color(0xFF991B1B),
                  ),
                  const SizedBox(height: 10),
                ],
                if (!_searched && !_loading) ...[
                  EfpCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(13),
                          decoration: const BoxDecoration(color: EfpColors.navySoft, shape: BoxShape.circle),
                          child: const Icon(Icons.person_search_rounded, color: EfpColors.navy, size: 28),
                        ),
                        const SizedBox(height: 12),
                        Text(l10n.findDriverHint, textAlign: TextAlign.center, style: const TextStyle(color: EfpColors.muted, fontSize: 13, height: 1.4)),
                        const SizedBox(height: 6),
                        Text(l10n.searchMinChars, textAlign: TextAlign.center, style: const TextStyle(color: EfpColors.muted, fontSize: 11.5)),
                      ],
                    ),
                  ),
                ] else if (!_loading && _searched && _results.isEmpty && _errorText == null) ...[
                  EfpCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(13),
                          decoration: const BoxDecoration(color: EfpColors.warningSoft, shape: BoxShape.circle),
                          child: const Icon(Icons.search_off_rounded, color: Color(0xFF92400E), size: 28),
                        ),
                        const SizedBox(height: 12),
                        Text(l10n.noDriversFound, textAlign: TextAlign.center, style: const TextStyle(color: EfpColors.muted, fontSize: 13, height: 1.4)),
                      ],
                    ),
                  ),
                ],
                ..._results.map((driver) => _DriverCard(driver: driver, languageCode: languageCode, onTap: () => _useDriver(driver))),
                const SizedBox(height: 6),
                OutlinedButton.icon(
                  onPressed: _openManual,
                  icon: const Icon(Icons.edit_note_rounded, size: 21),
                  label: Text(l10n.newPenaltyManual),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DriverCard extends StatelessWidget {
  const _DriverCard({required this.driver, required this.languageCode, required this.onTap});

  final Driver driver;
  final String languageCode;
  final VoidCallback onTap;

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((part) => part.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final licence = driver.licenceLevel;
    final hasLevel = licence != null && licence.trim().isNotEmpty;
    return EfpCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: EfpColors.navyGradient,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              _initials(driver.fullName),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  driver.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, color: EfpColors.ink),
                ),
                const SizedBox(height: 3),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      driver.licenceNumber,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5, fontWeight: FontWeight.w700, color: EfpColors.navy, letterSpacing: 0.2),
                    ),
                    Text(driver.phone, style: const TextStyle(fontSize: 11.5, color: EfpColors.muted)),
                  ],
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _MiniTag(
                      label: driver.vehicleType == 'other' ? l10n.otherVehicle : l10n.privateVehicle,
                      color: EfpColors.navy,
                      background: EfpColors.navySoft,
                    ),
                    if (hasLevel) _MiniTag(label: licence, color: EfpColors.green, background: EfpColors.successSoft),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: const BoxDecoration(color: EfpColors.successSoft, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_forward_rounded, color: EfpColors.green, size: 17),
              ),
              const SizedBox(height: 4),
              Text(l10n.useDriver, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: EfpColors.green)),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({required this.label, required this.color, required this.background});

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(6)),
      child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text, required this.background, required this.foreground});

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
