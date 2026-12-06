/// Surveillance de la délivrabilité Resend (D-68).
///
/// Route : `/admin/emails`. Réservé aux profils `is_admin`.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import 'legacy_admin_repository.dart';

class LegacyEmailMonitorScreen extends ConsumerWidget {
  const LegacyEmailMonitorScreen({super.key});

  String _label(String type) => switch (type) {
        'email.delivered' => 'Livré',
        'email.bounced' => 'Rebond',
        'email.complained' => 'Plainte',
        'email.failed' => 'Échec',
        'email.opened' => 'Ouvert',
        'email.clicked' => 'Cliqué',
        _ => type,
      };

  IconData _icon(String type) => switch (type) {
        'email.delivered' => Icons.mark_email_read_outlined,
        'email.bounced' => Icons.report_gmailerrorred_outlined,
        'email.complained' => Icons.warning_amber_rounded,
        'email.failed' => Icons.error_outline_rounded,
        _ => Icons.mail_outline_rounded,
      };

  String _date(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/'
      '${value.month.toString().padLeft(2, '0')}/${value.year} '
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final monitor = ref.watch(adminEmailMonitorProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(fallbackLocation: '/admin/deaths'),
        ),
        leadingWidth: 64,
        title: const Text('Délivrabilité e-mail'),
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: RefreshIndicator(
            onRefresh: () async => ref.invalidate(adminEmailMonitorProvider),
            child: monitor.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(20),
                child: SkeletonList(count: 3, padding: EdgeInsets.zero),
              ),
              error: (_, _) => Padding(
                padding: const EdgeInsets.all(20),
                child: ErrorState(
                  message: 'Impossible de charger les événements e-mail.',
                  onRetry: () => ref.invalidate(adminEmailMonitorProvider),
                ),
              ),
              data: (data) {
                if (data.events.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    children: const [
                      PageIntro(
                        eyebrow: 'Administration',
                        title: 'Délivrabilité\ne-mail',
                        subtitle:
                            'Les événements Resend (livraison, rebond, plainte) '
                            'apparaîtront ici.',
                      ),
                      SizedBox(height: 24),
                      EmptyState(
                        icon: Icons.mark_email_read_outlined,
                        title: 'Aucun événement',
                        message:
                            'Configure l’endpoint Resend pour commencer à '
                            'recevoir les accusés de livraison.',
                      ),
                    ],
                  );
                }
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                  children: [
                    PageIntro(
                      eyebrow: 'Administration',
                      title: 'Délivrabilité\ne-mail',
                      subtitle:
                          '${data.total} événement'
                          '${data.total > 1 ? 's' : ''} enregistré'
                          '${data.total > 1 ? 's' : ''}.',
                    ),
                    const SizedBox(height: 14),
                    _SummaryRow(data: data),
                    const SizedBox(height: 18),
                    for (var i = 0; i < data.events.length; i++)
                      FadeSlideIn(
                        delay: Duration(milliseconds: 20 * i),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: _EventCard(
                            event: data.events[i],
                            label: _label(data.events[i].eventType),
                            icon: _icon(data.events[i].eventType),
                            date: _date(data.events[i].createdAt),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.data});

  final LegacyEmailMonitor data;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            label: 'Livrés',
            value: data.delivered,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryCard(
            label: 'Rebonds',
            value: data.bounced,
            color: Theme.of(context).colorScheme.error,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryCard(
            label: 'Plaintes',
            value: data.complained,
            color: Theme.of(context).colorScheme.tertiary,
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Text(
            '$value',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.event,
    required this.label,
    required this.icon,
    required this.date,
  });

  final LegacyEmailEvent event;
  final String label;
  final IconData icon;
  final String date;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 21, color: colors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.titleSmall),
                Text(
                  event.recipient ?? 'Destinataire inconnu',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (event.subject != null)
                  Text(
                    event.subject!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                Text(
                  date,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
