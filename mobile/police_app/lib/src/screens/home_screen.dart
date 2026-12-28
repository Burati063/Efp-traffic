import 'package:efp_core/efp_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../pending_penalty_store.dart';
import '../providers.dart';
import 'find_driver_screen.dart';
import 'penalty_form_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, required this.profile});

  final StaffProfile profile;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(pendingPenaltiesProvider.notifier).sync();
    });
  }

  Future<void> _signOut() async {
    await ref.read(policeAuthControllerProvider.notifier).signOut();
  }

  void _openManual() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PenaltyFormScreen()));
  }

  void _openAutomatic() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FindDriverScreen()));
  }

  Future<void> _confirmDiscard(PendingPenalty pending) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.delete),
        content: Text(l10n.discardConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: EfpColors.danger,
              minimumSize: const Size(96, 44),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref.read(pendingPenaltiesProvider.notifier).discard(pending.draft.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final profile = ref.watch(policeAuthControllerProvider).profile ?? widget.profile;
    final pending = ref.watch(pendingPenaltiesProvider);
    final recent = ref.watch(recentPenaltiesProvider);

    final recentList = recent.valueOrNull ?? const <PenaltyListItem>[];
    final today = isoDateOnly(DateTime.now());
    final issuedToday = recentList.where((item) => item.penaltyDate.startsWith(today) && item.status != 'CANCELLED').length;

    return Scaffold(
      body: RefreshIndicator(
        color: EfpColors.navy,
        onRefresh: () async {
          ref.invalidate(recentPenaltiesProvider);
          await ref.read(pendingPenaltiesProvider.notifier).sync();
          await ref.read(recentPenaltiesProvider.future).catchError((_) => <PenaltyListItem>[]);
        },
        child: ListView(
          padding: EdgeInsets.zero,
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            // Hero header
            Container(
              decoration: const BoxDecoration(
                gradient: EfpColors.navyGreenGradient,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 14, 26),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const EfpLogoBadge(size: 50, padding: 6, radius: 16),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.appName,
                                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.2),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  l10n.governmentName,
                                  style: TextStyle(color: Colors.white.withValues(alpha: 0.76), fontSize: 11, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                          const LanguageToggle(onDark: true, compact: true),
                          IconButton(
                            tooltip: l10n.logout,
                            onPressed: _signOut,
                            icon: const Icon(Icons.logout_rounded, color: Colors.white, size: 21),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Text(
                        l10n.welcomeOfficer(profile.fullName),
                        style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w800, letterSpacing: -0.4),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: pending.online ? const Color(0xFF34D399) : EfpColors.yellow,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Text(
                            pending.online ? l10n.online : l10n.offline,
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 12.5, fontWeight: FontWeight.w600),
                          ),
                          if ((profile.policeId ?? '').isNotEmpty) ...[
                            Text('  ·  ', style: TextStyle(color: Colors.white.withValues(alpha: 0.45))),
                            Text(
                              profile.policeId!,
                              style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontSize: 12.5, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 18),
                      const BrandStrip(height: 4, width: 64, radius: 2),
                    ],
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quick stats
                  Row(
                    children: [
                      Expanded(
                        child: _StatTile(
                          icon: Icons.today_rounded,
                          label: l10n.statIssuedToday,
                          value: '$issuedToday',
                          accent: EfpColors.green,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatTile(
                          icon: Icons.cloud_upload_outlined,
                          label: l10n.statPendingSync,
                          value: '${pending.items.length}',
                          accent: pending.items.isEmpty ? EfpColors.navyMid : EfpColors.gold,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatTile(
                          icon: pending.online ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                          label: l10n.statusLabel,
                          value: pending.online ? l10n.online : l10n.offline,
                          accent: pending.online ? EfpColors.success : EfpColors.warning,
                          compactValue: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Actions
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _ActionCard(
                            icon: Icons.post_add_rounded,
                            title: l10n.newPenaltyManual,
                            subtitle: l10n.newPenaltyManualHint,
                            gradient: const LinearGradient(colors: [Color(0xFF12284C), Color(0xFF1F427F)]),
                            onTap: _openManual,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _ActionCard(
                            icon: Icons.person_search_rounded,
                            title: l10n.newPenaltyAuto,
                            subtitle: l10n.newPenaltyAutoHint,
                            gradient: const LinearGradient(colors: [Color(0xFF078930), Color(0xFF0B6E3B)]),
                            onTap: _openAutomatic,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Pending queue
                  if (pending.items.isNotEmpty || pending.lastSynced != null) ...[
                    _SectionHeader(
                      title: l10n.pendingQueueTitle,
                      trailing: pending.items.isEmpty
                          ? null
                          : TextButton.icon(
                              onPressed: pending.syncing ? null : () => ref.read(pendingPenaltiesProvider.notifier).sync(),
                              icon: pending.syncing
                                  ? const SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2))
                                  : const Icon(Icons.sync_rounded, size: 18),
                              label: Text(pending.syncing ? l10n.syncing : l10n.syncNow),
                            ),
                    ),
                    if (pending.lastSynced != null || pending.lastFailed != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _SyncResultBanner(
                          synced: pending.lastSynced ?? 0,
                          failed: pending.lastFailed ?? 0,
                        ),
                      ),
                    if (pending.items.isEmpty)
                      EfpCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle_outline_rounded, color: EfpColors.success, size: 20),
                            const SizedBox(width: 9),
                            Expanded(child: Text(l10n.noPending, style: const TextStyle(color: EfpColors.muted, fontSize: 13))),
                          ],
                        ),
                      )
                    else
                      ...pending.items.map(
                        (item) => _PendingCard(
                          pending: item,
                          onDelete: pending.syncing ? null : () => _confirmDiscard(item),
                        ),
                      ),
                    const SizedBox(height: 12),
                  ],

                  // Recent penalties
                  _SectionHeader(
                    title: l10n.recentPenalties,
                    trailing: IconButton(
                      tooltip: l10n.refresh,
                      onPressed: () => ref.invalidate(recentPenaltiesProvider),
                      icon: const Icon(Icons.refresh_rounded, size: 21, color: EfpColors.muted),
                    ),
                  ),
                  recent.when(
                    loading: () => const EfpCard(
                      padding: EdgeInsets.symmetric(vertical: 26),
                      child: Center(child: CircularProgressIndicator(strokeWidth: 2.4)),
                    ),
                    error: (error, _) => EfpCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(Icons.cloud_off_rounded, color: EfpColors.muted, size: 21),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              pending.online ? l10n.loadFailed : '${l10n.offline} · ${l10n.loadFailed}',
                              style: const TextStyle(color: EfpColors.muted, fontSize: 13),
                            ),
                          ),
                          TextButton(
                            onPressed: () => ref.invalidate(recentPenaltiesProvider),
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    ),
                    data: (items) {
                      if (items.isEmpty) {
                        return EfpCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: const BoxDecoration(color: EfpColors.navySoft, shape: BoxShape.circle),
                                child: const Icon(Icons.receipt_long_rounded, color: EfpColors.navy, size: 26),
                              ),
                              const SizedBox(height: 10),
                              Text(l10n.noRecentPenalties, textAlign: TextAlign.center, style: const TextStyle(color: EfpColors.muted, fontSize: 13)),
                            ],
                          ),
                        );
                      }
                      return Column(
                        children: items
                            .map((item) => _RecentPenaltyCard(item: item, languageCode: languageCode))
                            .toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(width: 4, height: 18, decoration: BoxDecoration(color: EfpColors.green, borderRadius: BorderRadius.circular(4))),
          const SizedBox(width: 8),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: EfpColors.ink))),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
    this.compactValue = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  final bool compactValue;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: EfpColors.border),
        boxShadow: [BoxShadow(color: EfpColors.navyDark.withValues(alpha: 0.04), blurRadius: 14, offset: const Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: accent.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 17, color: accent),
          ),
          const SizedBox(height: 9),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontWeight: FontWeight.w800, color: EfpColors.ink, fontSize: compactValue ? 15 : 21, height: 1.15),
          ),
          const SizedBox(height: 2),
          Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, color: EfpColors.muted, fontWeight: FontWeight.w600, height: 1.25)),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Gradient gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: EfpColors.navyDark.withValues(alpha: 0.16), blurRadius: 18, offset: const Offset(0, 9))],
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(13)),
                      child: Icon(icon, color: Colors.white, size: 24),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), shape: BoxShape.circle),
                      child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.w800, height: 1.2)),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontSize: 11.5, height: 1.3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SyncResultBanner extends StatelessWidget {
  const _SyncResultBanner({required this.synced, required this.failed});

  final int synced;
  final int failed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasFailure = failed > 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: hasFailure ? EfpColors.warningSoft : EfpColors.successSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: (hasFailure ? EfpColors.warning : EfpColors.success).withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Icon(
            hasFailure ? Icons.info_outline_rounded : Icons.cloud_done_rounded,
            size: 18,
            color: hasFailure ? const Color(0xFF92400E) : EfpColors.success,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.syncSummary(synced, failed),
              style: TextStyle(
                color: hasFailure ? const Color(0xFF92400E) : const Color(0xFF065F46),
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingCard extends StatelessWidget {
  const _PendingCard({required this.pending, this.onDelete});

  final PendingPenalty pending;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final draft = pending.draft;
    return EfpCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(color: EfpColors.goldSoft, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.cloud_upload_outlined, color: Color(0xFF92400E), size: 20),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        draft.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: EfpColors.ink),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('ETB ${formatAmount(draft.amount)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: EfpColors.ink)),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${draft.licenceNumber} · ${l10n.queuedSince(formatDateTimeDisplay(pending.createdAt))}',
                  style: const TextStyle(fontSize: 11.5, color: EfpColors.muted),
                ),
                if (pending.lastError != null) ...[
                  const SizedBox(height: 5),
                  Text(
                    l10n.lastError(localizeError(l10n, ApiException(pending.lastError!))),
                    style: const TextStyle(fontSize: 11.5, color: EfpColors.danger, fontWeight: FontWeight.w500),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.delete,
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded, color: EfpColors.muted, size: 20),
          ),
        ],
      ),
    );
  }
}

class _RecentPenaltyCard extends StatelessWidget {
  const _RecentPenaltyCard({required this.item, required this.languageCode});

  final PenaltyListItem item;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    return EfpCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(color: EfpColors.navySoft, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.receipt_long_rounded, color: EfpColors.navy, size: 20),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.referenceNumber,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12, fontWeight: FontWeight.w700, color: EfpColors.navy, letterSpacing: 0.2),
                ),
                const SizedBox(height: 4),
                Text(
                  item.driverName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: EfpColors.ink),
                ),
                const SizedBox(height: 2),
                Text(
                  item.offenceFor(languageCode),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: EfpColors.muted, height: 1.3),
                ),
                if (item.annexBActions.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded, size: 14, color: EfpColors.danger),
                      const SizedBox(width: 4),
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
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('ETB ${formatAmount(item.amount)}', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: EfpColors.ink)),
              const SizedBox(height: 8),
              StatusPill(status: item.status, dense: true),
            ],
          ),
        ],
      ),
    );
  }
}
