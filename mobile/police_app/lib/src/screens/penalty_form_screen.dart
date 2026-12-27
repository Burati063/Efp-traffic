import 'package:efp_core/efp_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../providers.dart';
import 'result_screen.dart';

class PenaltyFormScreen extends ConsumerWidget {
  const PenaltyFormScreen({super.key, this.initialDriver, this.autoMode = false});

  final Driver? initialDriver;
  final bool autoMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final catalogue = ref.watch(catalogueProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(autoMode ? l10n.autoPenaltyTitle : l10n.manualPenaltyTitle),
        titleTextStyle: const TextStyle(color: EfpColors.ink, fontSize: 18.5, fontWeight: FontWeight.w800),
        actions: const [
          Padding(padding: EdgeInsets.only(right: 14), child: LanguageToggle(compact: true)),
        ],
      ),
      body: Column(
        children: [
          const BrandStrip(height: 4),
          Expanded(
            child: catalogue.when(
              loading: () => const Center(child: CircularProgressIndicator(strokeWidth: 2.4)),
              error: (error, _) => _CatalogueError(ref: ref),
              data: (data) => data.categories.isEmpty
                  ? _CatalogueError(ref: ref)
                  : _PenaltyFormBody(
                      catalogue: data,
                      initialDriver: initialDriver,
                      autoMode: autoMode,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CatalogueError extends StatelessWidget {
  const _CatalogueError({required this.ref});

  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: EfpCard(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(color: EfpColors.dangerSoft, shape: BoxShape.circle),
                child: const Icon(Icons.cloud_off_rounded, color: EfpColors.danger, size: 28),
              ),
              const SizedBox(height: 14),
              Text(l10n.loadCatalogueFailed, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: EfpColors.ink)),
              const SizedBox(height: 6),
              Text(l10n.offlineQueuedNotice, textAlign: TextAlign.center, style: const TextStyle(color: EfpColors.muted, fontSize: 12.5, height: 1.35)),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => ref.invalidate(catalogueProvider),
                icon: const Icon(Icons.refresh_rounded, size: 19),
                label: Text(l10n.retry),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PenaltyFormBody extends ConsumerStatefulWidget {
  const _PenaltyFormBody({required this.catalogue, this.initialDriver, required this.autoMode});

  final CatalogueData catalogue;
  final Driver? initialDriver;
  final bool autoMode;

  @override
  ConsumerState<_PenaltyFormBody> createState() => _PenaltyFormBodyState();
}

class _PenaltyFormBodyState extends ConsumerState<_PenaltyFormBody> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _licenceController;
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _levelController;
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;

  late String _categoryId;
  String? _offenceId;
  late String _vehicleType;
  late String _language;
  DateTime _penaltyDate = DateTime.now();
  bool _submitting = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final driver = widget.initialDriver;
    _licenceController = TextEditingController(text: driver?.licenceNumber ?? '');
    _nameController = TextEditingController(text: driver?.fullName ?? '');
    _phoneController = TextEditingController(text: driver?.phone ?? '');
    _levelController = TextEditingController(text: driver?.licenceLevel ?? '');
    _amountController = TextEditingController();
    _notesController = TextEditingController();
    _vehicleType = driver?.vehicleType == 'other' ? 'other' : 'private';
    _language = ref.read(localeControllerProvider).languageCode == 'am' ? 'am' : 'en';
    _categoryId = widget.catalogue.categories.first.id;
    _offenceId = null;
    final category = widget.catalogue.categoryById(_categoryId);
    if (category != null) _amountController.text = formatAmount(category.defaultAmount);
  }

  @override
  void dispose() {
    _licenceController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _levelController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  PenaltyCategory get _category => widget.catalogue.categoryById(_categoryId)!;

  List<PenaltyOffence> get _offences => widget.catalogue.offencesFor(_categoryId);

  void _onCategoryChanged(String? value) {
    if (value == null) return;
    final category = widget.catalogue.categoryById(value);
    if (category == null) return;
    setState(() {
      _categoryId = value;
      _offenceId = null;
      _amountController.text = formatAmount(category.defaultAmount);
      _errorText = null;
    });
  }

  void _onOffenceChanged(String? value) {
    if (value == null) return;
    PenaltyOffence? selected;
    for (final offence in _offences) {
      if (offence.id == value) selected = offence;
    }
    setState(() {
      _offenceId = value;
      if (selected != null) _amountController.text = formatAmount(selected.defaultAmount);
      _errorText = null;
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _penaltyDate,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year, now.month, now.day),
    );
    if (picked != null && mounted) setState(() => _penaltyDate = picked);
  }

  String _validationMessage(AppLocalizations l10n, String code) {
    final category = _category;
    switch (code) {
      case 'INVALID_PHONE':
        return l10n.validationPhone;
      case 'AMOUNT_OUT_OF_RANGE':
        return l10n.validationAmount(formatAmount(category.minAmount), formatAmount(category.maxAmount));
      case 'INVALID_CATEGORY':
      case 'INVALID_OFFENCE':
        return l10n.validationCategory;
      default:
        return l10n.validationRequired;
    }
  }

  Future<void> _submit() async {
    if (_submitting) return;
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context);
    final category = _category;
    setState(() => _errorText = null);

    final offenceId = _offenceId;
    if (offenceId == null) {
      setState(() => _errorText = l10n.validationCategory);
      return;
    }
    final amount = double.tryParse(_amountController.text.replaceAll(',', '').trim());
    if (amount == null) {
      setState(() => _errorText = l10n.validationAmount(formatAmount(category.minAmount), formatAmount(category.maxAmount)));
      return;
    }

    final draft = PenaltyDraft(
      id: const Uuid().v4(),
      licenceNumber: _licenceController.text.trim().toUpperCase(),
      fullName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      licenceLevel: _levelController.text.trim().isEmpty ? null : _levelController.text.trim(),
      vehicleType: _vehicleType,
      categoryId: _categoryId,
      offenceId: offenceId,
      amount: amount,
      penaltyDate: _penaltyDate,
      language: _language,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
    );

    final validation = validatePenaltyDraft(draft, minAmount: category.minAmount, maxAmount: category.maxAmount);
    if (validation != null) {
      setState(() => _errorText = _validationMessage(l10n, validation));
      return;
    }

    setState(() => _submitting = true);
    final outcome = await ref.read(pendingPenaltiesProvider.notifier).submit(draft);
    if (!mounted) return;
    if (outcome.error != null) {
      setState(() {
        _submitting = false;
        _errorText = localizeError(l10n, outcome.error);
      });
      return;
    }
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ResultScreen(outcome: outcome)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final offline = !ref.watch(pendingPenaltiesProvider.select((state) => state.online));
    final offences = _offences;
    final category = _category;

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          if (offline) ...[
            _Notice(
              icon: Icons.cloud_off_rounded,
              text: l10n.offlineQueuedNotice,
              background: EfpColors.warningSoft,
              foreground: const Color(0xFF92400E),
            ),
            const SizedBox(height: 12),
          ],
          if (widget.autoMode) ...[
            _Notice(
              icon: Icons.auto_awesome_rounded,
              text: l10n.autoFilled,
              background: EfpColors.navySoft,
              foreground: EfpColors.navy,
            ),
            const SizedBox(height: 12),
          ],

          _FormSection(
            icon: Icons.person_outline_rounded,
            title: l10n.driverSection,
            children: [
              TextFormField(
                controller: _licenceController,
                enabled: !_submitting,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.licenceNumber,
                  hintText: l10n.licenceNumberHint,
                  prefixIcon: const Icon(Icons.credit_card_rounded),
                ),
                validator: (value) => (value == null || value.trim().isEmpty) ? l10n.validationRequired : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                enabled: !_submitting,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.fullName,
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                ),
                validator: (value) => (value == null || value.trim().isEmpty) ? l10n.validationRequired : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                enabled: !_submitting,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.phone,
                  hintText: l10n.phoneHint,
                  prefixIcon: const Icon(Icons.phone_iphone_rounded),
                ),
                validator: (value) => isValidEthiopianPhone(value ?? '') ? null : l10n.validationPhone,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _levelController,
                enabled: !_submitting,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.licenceLevel,
                  hintText: l10n.licenceLevelHint,
                  prefixIcon: const Icon(Icons.workspace_premium_outlined),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      key: ValueKey('vehicle-$_vehicleType'),
                      initialValue: _vehicleType,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: l10n.vehicleType, prefixIcon: const Icon(Icons.directions_car_outlined)),
                      items: [
                        DropdownMenuItem(value: 'private', child: Text(l10n.privateVehicle, overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: 'other', child: Text(l10n.otherVehicle, overflow: TextOverflow.ellipsis)),
                      ],
                      onChanged: _submitting ? null : (value) => setState(() => _vehicleType = value ?? 'private'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      key: ValueKey('sms-lang-$_language'),
                      initialValue: _language,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: l10n.smsLanguage, prefixIcon: const Icon(Icons.sms_outlined)),
                      items: [
                        DropdownMenuItem(value: 'en', child: Text(l10n.english, overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: 'am', child: Text(l10n.amharic, overflow: TextOverflow.ellipsis)),
                      ],
                      onChanged: _submitting ? null : (value) => setState(() => _language = value == 'am' ? 'am' : 'en'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          _FormSection(
            icon: Icons.gavel_rounded,
            title: l10n.penaltySection,
            children: [
              DropdownButtonFormField<String>(
                key: ValueKey('category-$_categoryId'),
                initialValue: _categoryId,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.category, prefixIcon: const Icon(Icons.category_outlined)),
                items: widget.catalogue.categories
                    .map((item) => DropdownMenuItem(
                          value: item.id,
                          child: Text(
                            '${item.categoryNumber}. ${item.nameFor(languageCode)}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ))
                    .toList(),
                onChanged: _submitting ? null : _onCategoryChanged,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: ValueKey('offence-$_categoryId-$_offenceId'),
                initialValue: _offenceId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.offence,
                  hintText: l10n.selectOffence,
                  prefixIcon: const Icon(Icons.list_alt_rounded),
                ),
                items: offences
                    .map((item) => DropdownMenuItem(
                          value: item.id,
                          child: Text(item.nameFor(languageCode), overflow: TextOverflow.ellipsis),
                        ))
                    .toList(),
                onChanged: _submitting ? null : _onOffenceChanged,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                enabled: !_submitting,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.amount,
                  prefixText: 'ETB ',
                  prefixIcon: const Icon(Icons.payments_outlined),
                  helperText: l10n.defaultFineRange(formatAmount(category.defaultAmount), formatAmount(category.minAmount), formatAmount(category.maxAmount)),
                  helperMaxLines: 2,
                ),
                validator: (value) {
                  final parsed = double.tryParse((value ?? '').replaceAll(',', '').trim());
                  if (parsed == null || parsed < category.minAmount - 0.001 || parsed > category.maxAmount + 0.001) {
                    return l10n.validationAmount(formatAmount(category.minAmount), formatAmount(category.maxAmount));
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _submitting ? null : _pickDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: l10n.penaltyDate,
                    prefixIcon: const Icon(Icons.event_outlined),
                    suffixIcon: const Icon(Icons.expand_more_rounded),
                  ),
                  child: Text(formatDateOnly(_penaltyDate), style: const TextStyle(fontSize: 15, color: EfpColors.ink, fontWeight: FontWeight.w500)),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                enabled: !_submitting,
                maxLines: 2,
                maxLength: 300,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.notes,
                  hintText: l10n.notesHint,
                  prefixIcon: const Padding(padding: EdgeInsets.only(bottom: 22), child: Icon(Icons.notes_rounded)),
                  counterText: '',
                ),
              ),
            ],
          ),

          if (_errorText != null) ...[
            const SizedBox(height: 14),
            _Notice(
              icon: Icons.error_outline_rounded,
              text: _errorText!,
              background: EfpColors.dangerSoft,
              foreground: const Color(0xFF991B1B),
            ),
          ],
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: _submitting
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white)),
                      const SizedBox(width: 10),
                      Text(l10n.submitting),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.send_rounded, size: 19),
                      const SizedBox(width: 8),
                      Text(l10n.submitPenalty),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _FormSection extends StatelessWidget {
  const _FormSection({required this.icon, required this.title, required this.children});

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return EfpCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(color: EfpColors.navySoft, borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: EfpColors.navy, size: 18),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: EfpColors.ink)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text, required this.background, required this.foreground});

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
