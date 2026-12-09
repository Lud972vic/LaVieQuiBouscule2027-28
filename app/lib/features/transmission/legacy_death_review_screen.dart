/// Revue des actes de décès déposés (D-57).
///
/// Route : `/admin/deaths`. Réservée aux profils `is_admin`.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../ui/app_motion.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/brand.dart';
import 'legacy_admin_repository.dart';

class LegacyDeathReviewScreen extends ConsumerStatefulWidget {
  const LegacyDeathReviewScreen({super.key});

  @override
  ConsumerState<LegacyDeathReviewScreen> createState() =>
      _LegacyDeathReviewScreenState();
}

class _LegacyDeathReviewScreenState
    extends ConsumerState<LegacyDeathReviewScreen> {
  String? _busyId;

  Future<void> _view(LegacyDeathReview review) async {
    final path = review.certificatePath;
    if (path == null) return;
    await ref
        .read(legacyAdminRepositoryProvider)
        .logCertificateView(review.caseId);
    final url = await ref
        .read(legacyAdminRepositoryProvider)
        .certificateUrl(path);
    if (url == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Acte introuvable.')),
        );
      }
      return;
    }
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Future<void> _approve(LegacyDeathReview review) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.verified_outlined, size: 34),
        title: const Text('Valider cet acte ?'),
        content: Text(
          'La grâce de 14 jours commencera pour ${review.ownerName}. '
          'Ses messages « au décès » seront libérés à l’échéance si elle '
          'ne confirme pas être en vie.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Valider'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busyId = review.caseId);
    try {
      final count = await ref.read(legacyAdminRepositoryProvider).review(
            caseId: review.caseId,
            approve: true,
          );
      if (!mounted) return;
      ref.invalidate(pendingDeathReviewsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Acte validé. $count dossier${count > 1 ? 's' : ''} en grâce.',
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Validation impossible.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _reject(LegacyDeathReview review) async {
    final reason = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.gpp_bad_outlined,
          size: 34,
          color: Theme.of(dialogContext).colorScheme.error,
        ),
        title: const Text('Refuser cet acte ?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Aucun message ne sera libéré. Le motif sera transmis au '
              'propriétaire et au contact.',
              style: Theme.of(dialogContext).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reason,
              autofocus: true,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Motif du refus',
                hintText: 'Acte illisible, autorité non reconnue…',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Refuser'),
          ),
        ],
      ),
    );
    final text = reason.text.trim();
    reason.dispose();
    if (confirmed != true || !mounted) return;

    setState(() => _busyId = review.caseId);
    try {
      await ref.read(legacyAdminRepositoryProvider).review(
            caseId: review.caseId,
            approve: false,
            reason: text.isEmpty ? null : text,
          );
      if (!mounted) return;
      ref.invalidate(pendingDeathReviewsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Acte refusé. Aucun message libéré.')),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Refus impossible.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reviews = ref.watch(pendingDeathReviewsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(fallbackLocation: '/profile'),
        ),
        leadingWidth: 64,
        title: Text(AppLocalizations.of(context)!.adminDeathReviewTitle),
        actions: [
          IconButton(
            tooltip: 'Délivrabilité e-mail',
            onPressed: () => context.push('/admin/emails'),
            icon: const Icon(Icons.mark_email_read_outlined),
          ),
          IconButton(
            tooltip: 'Journal d’audit',
            onPressed: () => context.push('/admin/audit'),
            icon: const Icon(Icons.history_rounded),
          ),
        ],
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: RefreshIndicator(
            onRefresh: () async => ref.invalidate(pendingDeathReviewsProvider),
            child: reviews.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(20),
                child: SkeletonList(count: 3, padding: EdgeInsets.zero),
              ),
              error: (_, _) => Padding(
                padding: const EdgeInsets.all(20),
                child: ErrorState(
                  message: 'Impossible de charger la file de vérification.',
                  onRetry: () => ref.invalidate(pendingDeathReviewsProvider),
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
                        title: 'Aucun acte\nà vérifier',
                        subtitle:
                            'Les actes déposés par les contacts de confiance '
                            'apparaîtront ici avant toute libération.',
                      ),
                      SizedBox(height: 24),
                      EmptyState(
                        icon: Icons.verified_outlined,
                        title: 'File vide',
                        message: 'Tout est à jour. Aucun dossier en attente.',
                      ),
                    ],
                  );
                }
                return ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                  itemCount: list.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return PageIntro(
                        eyebrow: 'Administration',
                        title: 'Actes\nà vérifier',
                        subtitle:
                            '${list.length} acte'
                            '${list.length > 1 ? 's' : ''} en attente de revue.',
                      );
                    }
                    final review = list[index - 1];
                    return FadeSlideIn(
                      delay: Duration(milliseconds: 30 * index),
                      child: _ReviewCard(
                        review: review,
                        busy: _busyId == review.caseId,
                        onView: () => _view(review),
                        onApprove: () => _approve(review),
                        onReject: () => _reject(review),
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

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.review,
    required this.busy,
    required this.onView,
    required this.onApprove,
    required this.onReject,
  });

  final LegacyDeathReview review;
  final bool busy;
  final VoidCallback onView;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  String _date(DateTime? value) => value == null
      ? '—'
      : '${value.day.toString().padLeft(2, '0')}/'
            '${value.month.toString().padLeft(2, '0')}/${value.year}';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.tertiaryContainer,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.description_outlined,
                  color: colors.onTertiaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.ownerName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      'Déposé par ${review.reporterName ?? 'un contact'} · '
                      '${_date(review.reportedAt)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _InfoRow(label: 'Autorité', value: review.authority ?? '—'),
          _InfoRow(label: 'Référence', value: review.reference ?? '—'),
          _InfoRow(label: 'Date de l’acte', value: _date(review.issuedOn)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: busy ? null : onView,
                icon: const Icon(Icons.open_in_new_rounded, size: 17),
                label: const Text('Voir l’acte'),
              ),
              TextButton.icon(
                onPressed: busy ? null : onReject,
                style: TextButton.styleFrom(foregroundColor: colors.error),
                icon: const Icon(Icons.close_rounded, size: 17),
                label: const Text('Refuser'),
              ),
              FilledButton.icon(
                onPressed: busy ? null : onApprove,
                icon: busy
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_rounded, size: 17),
                label: const Text('Valider'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class LegacyAdminCard extends ConsumerWidget {
  const LegacyAdminCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(isAdminProvider).value ?? false;
    if (!admin) return const SizedBox.shrink();
    final count = ref.watch(pendingDeathReviewsProvider).value?.length;
    final colors = Theme.of(context).colorScheme;
    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.admin_panel_settings_outlined,
                  color: colors.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Administration',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      count == null
                          ? 'Vérification des actes de décès'
                          : '$count acte${count > 1 ? 's' : ''} à vérifier',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              onPressed: () => context.push('/admin'),
              icon: const Icon(Icons.admin_panel_settings_outlined, size: 18),
              label: const Text('Ouvrir l’administration'),
            ),
          ),
        ],
      ),
    );
  }
}
