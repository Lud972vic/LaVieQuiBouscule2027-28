import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/brand.dart';
import '../beta/beta_service.dart';
import '../transmission/legacy_admin_repository.dart';
import 'admin_ui.dart';

class AdminBetaScreen extends ConsumerWidget {
  const AdminBetaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final admin = ref.watch(isAdminProvider).value ?? false;
    final metrics = ref.watch(betaMetricsProvider);
    final feedback = ref.watch(betaFeedbackProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(fallbackLocation: '/admin'),
        ),
        leadingWidth: 64,
        title: Text(l10n.adminBeta),
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: !admin
              ? Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(l10n.adminReserved),
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(betaMetricsProvider);
                    ref.invalidate(betaFeedbackProvider);
                    await Future<void>.delayed(
                      const Duration(milliseconds: 300),
                    );
                  },
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                    children: [
                      PageIntro(
                        eyebrow: 'Phase 1',
                        title: 'Beta\nprivée',
                        subtitle: l10n.adminBetaSubtitle,
                      ),
                      const SizedBox(height: 16),
                      const AdminMfaBanner(),
                      metrics.when(
                        loading: () => const LinearProgressIndicator(),
                        error: (_, _) => const SurfaceCard(
                          padding: EdgeInsets.all(16),
                          child: Text('Métriques indisponibles.'),
                        ),
                        data: (data) => _BetaMetrics(data: data),
                      ),
                      const SizedBox(height: 22),
                      SectionHeader(
                        eyebrow: 'Retours',
                        title: l10n.betaFeedbackTitle,
                      ),
                      const SizedBox(height: 12),
                      feedback.when(
                        loading: () => const LinearProgressIndicator(),
                        error: (_, _) => const SurfaceCard(
                          padding: EdgeInsets.all(16),
                          child: Text('Retours indisponibles.'),
                        ),
                        data: (items) {
                          if (items.isEmpty) {
                            return SurfaceCard(
                              padding: const EdgeInsets.all(16),
                              child: Text(l10n.adminBetaNoFeedback),
                            );
                          }
                          return Column(
                            children: [
                              for (final item in items)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: _FeedbackCard(
                                    item: item,
                                    onStatus: (status) async {
                                      await ref
                                          .read(betaServiceProvider)
                                          .setFeedbackStatus(
                                            item['id'] as String,
                                            status,
                                          );
                                      ref.invalidate(betaFeedbackProvider);
                                      ref.invalidate(betaMetricsProvider);
                                    },
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _BetaMetrics extends StatelessWidget {
  const _BetaMetrics({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = [
      (l10n.adminBetaAccounts, data['accounts'], Icons.people_outline),
      (l10n.adminBetaBetaAccounts, data['beta_accounts'], Icons.science_outlined),
      (l10n.adminBetaCircles, data['circles'], Icons.groups_outlined),
      (l10n.adminBetaMessages, data['messages'], Icons.chat_bubble_outline),
      (l10n.adminBetaMemories, data['memories'], Icons.auto_stories_outlined),
      (l10n.adminBetaMedia, data['media'], Icons.photo_library_outlined),
      (l10n.adminBetaActive7d, data['active_7d'], Icons.timeline_outlined),
      (l10n.adminBetaFeedbackNew, data['feedback_new'], Icons.inbox_outlined),
    ];
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final item in items)
          SizedBox(
            width: 158,
            child: SurfaceCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    item.$3,
                    size: 20,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${item.$2 ?? 0}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text(
                    item.$1,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({required this.item, required this.onStatus});

  final Map<String, dynamic> item;
  final Future<void> Function(String status) onStatus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final status = item['status'] as String? ?? 'new';
    final category = switch (item['category']) {
      'bug' => l10n.betaFeedbackCategoryBug,
      'idea' => l10n.betaFeedbackCategoryIdea,
      _ => l10n.betaFeedbackCategoryOther,
    };
    final created = DateTime.tryParse('${item['created_at']}')?.toLocal();
    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${item['display_name'] ?? '?'} · $category',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              _StatusChip(status: status),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${item['email'] ?? ''}${created == null ? '' : ' · ${created.day.toString().padLeft(2, '0')}/${created.month.toString().padLeft(2, '0')}/${created.year}'}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          Text(item['message'] as String? ?? ''),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              if (status == 'new')
                TextButton(
                  onPressed: () => onStatus('read'),
                  child: Text(l10n.adminBetaMarkRead),
                ),
              if (status != 'done')
                FilledButton.tonal(
                  onPressed: () => onStatus('done'),
                  child: Text(l10n.adminBetaMarkDone),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final label = switch (status) {
      'read' => 'Lu',
      'done' => 'Traité',
      _ => 'Nouveau',
    };
    return Chip(
      label: Text(label),
      visualDensity: VisualDensity.compact,
      side: BorderSide.none,
      backgroundColor: status == 'new'
          ? Theme.of(context).colorScheme.primaryContainer
          : Theme.of(context).colorScheme.surfaceContainerHigh,
    );
  }
}
