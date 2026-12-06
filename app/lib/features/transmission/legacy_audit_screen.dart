/// Journal d'audit des décisions admin (D-66).
///
/// Route : `/admin/audit`. Réservé aux profils `is_admin`.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import 'legacy_admin_repository.dart';

class LegacyAuditScreen extends ConsumerWidget {
  const LegacyAuditScreen({super.key});

  String _actionLabel(String action) => switch (action) {
        'legacy_death.approve' => 'Acte validé',
        'legacy_death.reject' => 'Acte refusé',
        'legacy_certificate.view' => 'Acte consulté',
        'circle.create' => 'Cercle créé',
        _ => action,
      };

  IconData _actionIcon(String action) => switch (action) {
        'legacy_death.approve' => Icons.verified_outlined,
        'legacy_death.reject' => Icons.gpp_bad_outlined,
        'legacy_certificate.view' => Icons.visibility_outlined,
        'circle.create' => Icons.group_add_outlined,
        _ => Icons.history_rounded,
      };

  String _date(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/'
      '${value.month.toString().padLeft(2, '0')}/${value.year} '
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(adminAuditLogsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(fallbackLocation: '/admin/deaths'),
        ),
        leadingWidth: 64,
        title: const Text('Journal d’audit'),
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: RefreshIndicator(
            onRefresh: () async => ref.invalidate(adminAuditLogsProvider),
            child: logs.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(20),
                child: SkeletonList(count: 4, padding: EdgeInsets.zero),
              ),
              error: (_, _) => Padding(
                padding: const EdgeInsets.all(20),
                child: ErrorState(
                  message: 'Impossible de charger le journal.',
                  onRetry: () => ref.invalidate(adminAuditLogsProvider),
                ),
              ),
              data: (list) {
                if (list.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    children: const [
                      PageIntro(
                        eyebrow: 'Administration',
                        title: 'Journal\nd’audit',
                        subtitle:
                            'Les décisions de validation ou de refus des actes '
                            'apparaîtront ici.',
                      ),
                      SizedBox(height: 24),
                      EmptyState(
                        icon: Icons.history_rounded,
                        title: 'Aucune décision',
                        message: 'Le journal est vide pour le moment.',
                      ),
                    ],
                  );
                }
                return ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                  itemCount: list.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return PageIntro(
                        eyebrow: 'Administration',
                        title: 'Journal\nd’audit',
                        subtitle:
                            '${list.length} entrée'
                            '${list.length > 1 ? 's' : ''} récente'
                            '${list.length > 1 ? 's' : ''}.',
                      );
                    }
                    final entry = list[index - 1];
                    return FadeSlideIn(
                      delay: Duration(milliseconds: 25 * index),
                      child: SurfaceCard(
                        padding: const EdgeInsets.all(15),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).colorScheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _actionIcon(entry.action),
                                size: 20,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSecondaryContainer,
                              ),
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _actionLabel(entry.action),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${entry.actorName ?? 'Admin'} · '
                                    '${_date(entry.createdAt)}',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  if (entry.metadata['resolution'] != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(
                                        'Motif : ${entry.metadata['resolution']}',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
