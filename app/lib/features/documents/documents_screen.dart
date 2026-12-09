import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import '../family/circle_detail_screen.dart';
import 'documents_repository.dart';

/// Documents d'un cercle : liste + création/édition via Quill.
///
/// Route : `/circles/:circleId/documents` (depuis le détail du cercle).
/// Tout membre du cercle peut créer et modifier (RLS en base).
class CircleDocumentsScreen extends ConsumerWidget {
  const CircleDocumentsScreen({super.key, required this.circleId});

  final String circleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documents = ref.watch(circleDocumentsProvider(circleId));
    final circleName = ref.watch(circleNameProvider(circleId));

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(fallbackLocation: '/circles'),
        ),
        leadingWidth: 64,
        title: Text(circleName.value ?? AppLocalizations.of(context)!.documentsTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/circles/$circleId/documents/new'),
        icon: const Icon(Icons.note_add_outlined),
        label: Text(AppLocalizations.of(context)!.documentsNew),
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: RefreshIndicator(
            onRefresh: () async =>
                ref.invalidate(circleDocumentsProvider(circleId)),
            child: documents.when(
              loading: () => ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
                children: const [
                  SkeletonList(count: 3, padding: EdgeInsets.zero),
                ],
              ),
              error: (error, _) => ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  ErrorState(
                    message: 'Impossible de charger les documents.',
                    onRetry: () =>
                        ref.invalidate(circleDocumentsProvider(circleId)),
                  ),
                ],
              ),
              data: (list) {
                if (list.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
                    children: [
                      PageIntro(
                        eyebrow: 'Documents familiaux',
                        title: 'Racontez, écrivez,\nconservez',
                        subtitle:
                            'Recettes, récits, histoire de famille : '
                            'des textes riches partagés dans ce cercle.',
                      ),
                      const SizedBox(height: 26),
                      EmptyState(
                        icon: Icons.auto_stories_outlined,
                        title: 'Aucun document pour l\'instant',
                        message:
                            'Créez le premier document du cercle avec '
                            'le bouton ci-dessous.',
                      ),
                    ],
                  );
                }
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
                  children: [
                    PageIntro(
                      eyebrow: 'Documents familiaux',
                      title: AppLocalizations.of(context)!.documentsSectionTitle,
                      subtitle:
                          '${list.length} document${list.length > 1 ? 's' : ''} '
                          'partagé${list.length > 1 ? 's' : ''} par les membres.',
                    ),
                    const SizedBox(height: 20),
                    for (var i = 0; i < list.length; i++) ...[
                      FadeSlideIn(
                        delay: Duration(milliseconds: 40 * i),
                        child: _DocumentTile(
                          document: list[i],
                          circleId: circleId,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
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

class _DocumentTile extends ConsumerWidget {
  const _DocumentTile({required this.document, required this.circleId});

  final FamilyDocument document;
  final String circleId;

  String get _dateLabel {
    final d = document.updatedAt;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final that = DateTime(d.year, d.month, d.day);
    final diff = today.difference(that).inDays;
    if (diff <= 0) return 'aujourd’hui';
    if (diff == 1) return 'hier';
    if (diff < 7) return 'il y a $diff jours';
    return 'le ${d.day}/${d.month}/${d.year}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PressableScale(
      onTap: () =>
          context.push('/circles/$circleId/documents/${document.id}'),
      child: SurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.primaryContainer.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                Icons.description_outlined,
                size: 21,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    document.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Modifié $_dateLabel',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: AppLocalizations.of(context)!.documentsShare,
              onPressed: () => _share(context, ref),
              icon: const Icon(Icons.forum_outlined, size: 20),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: Theme.of(context).colorScheme.outline,
            ),
          ],
        ),
      ),
    );
  }

  /// Publie une carte du document dans le chat du cercle (D-41).
  Future<void> _share(BuildContext context, WidgetRef ref) async {
    try {
      await ref
          .read(documentsRepositoryProvider)
          .shareInCircleChat(document.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '« ${document.title} » partagé dans le chat du cercle.',
          ),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Partage dans le chat impossible.')),
      );
    }
  }
}
