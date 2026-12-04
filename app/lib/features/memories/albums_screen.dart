/// Albums photo/vidéo d'un cercle (Phase 4, D-46).
///
/// Route : `/circles/:circleId/albums`. Affiche le stockage utilisé, l'accès
/// à « Notre histoire » et la liste des albums. Tout membre du cercle peut
/// créer un album et y ajouter des médias.
library;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/app_theme.dart';
import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import 'memories_repository.dart';

class AlbumsScreen extends ConsumerWidget {
  const AlbumsScreen({super.key, required this.circleId});

  final String circleId;

  Future<void> _createAlbum(BuildContext context, WidgetRef ref) async {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final created = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.photo_album_outlined, size: 34),
        title: const Text('Nouvel album'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Titre de l’album',
                hintText: 'Ex. Vacances 2026',
                prefixIcon: Icon(Icons.title_rounded),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descriptionController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Description (facultatif)',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, titleController.text),
            child: const Text('Créer'),
          ),
        ],
      ),
    );
    final description = descriptionController.text;
    titleController.dispose();
    descriptionController.dispose();
    if (created == null || created.trim().isEmpty || !context.mounted) return;

    try {
      final albumId = await ref.read(memoriesRepositoryProvider).createAlbum(
            circleId: circleId,
            title: created,
            description: description,
          );
      if (!context.mounted) return;
      ref.invalidate(albumsProvider(circleId));
      context.push(
        '/circles/$circleId/albums/$albumId?title=${Uri.encodeComponent(created)}',
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Création de l’album impossible.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider(circleId));
    final storage = ref.watch(circleStorageProvider(circleId));

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: SoftBackButton(fallbackLocation: '/circles/$circleId'),
        ),
        leadingWidth: 64,
        title: const Text('Souvenirs'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createAlbum(context, ref),
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: const Text('Nouvel album'),
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(albumsProvider(circleId));
              ref.invalidate(circleStorageProvider(circleId));
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
              children: [
                PageIntro(
                  eyebrow: 'Souvenirs de famille',
                  title: 'Les albums\ndu cercle',
                  subtitle:
                      'Photos et vidéos réunies par souvenir. Tout le cercle '
                      'peut consulter et enrichir les albums.',
                  trailing: albums.hasValue
                      ? StatusPill(
                          label: '${albums.value!.length}',
                          icon: Icons.photo_library_outlined,
                          tone: PillTone.success,
                        )
                      : null,
                ),
                const SizedBox(height: 18),
                _StorageCard(usage: storage.value),
                const SizedBox(height: 12),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 60),
                  child: SurfaceCard(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .secondaryContainer,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            Icons.auto_stories_outlined,
                            color: Theme.of(context)
                                .colorScheme
                                .onSecondaryContainer,
                          ),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Notre histoire',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                'Récits, anecdotes et souvenirs datés',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Ouvrir Notre histoire',
                          onPressed: () =>
                              context.push('/circles/$circleId/story'),
                          icon: const Icon(Icons.arrow_forward_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SectionHeader(
                  eyebrow: 'Photos et vidéos',
                  title: 'Albums',
                  trailing: albums.hasValue
                      ? StatusPill(
                          label: '${albums.value!.length}',
                          tone: PillTone.neutral,
                        )
                      : null,
                ),
                const SizedBox(height: 12),
                albums.when(
                  loading: () => const SkeletonList(
                    count: 3,
                    padding: EdgeInsets.zero,
                  ),
                  error: (_, _) => ErrorState(
                    message: 'Impossible de charger les albums.',
                    onRetry: () => ref.invalidate(albumsProvider(circleId)),
                  ),
                  data: (list) {
                    if (list.isEmpty) {
                      return EmptyState(
                        icon: Icons.photo_album_outlined,
                        title: 'Aucun album pour l’instant',
                        message:
                            'Créez un album puis ajoutez les photos et vidéos '
                            'de vos souvenirs.',
                        actionLabel: 'Créer un album',
                        onAction: () => _createAlbum(context, ref),
                      );
                    }
                    return Column(
                      children: [
                        for (var i = 0; i < list.length; i++) ...[
                          FadeSlideIn(
                            delay: Duration(milliseconds: 40 * i),
                            child: PressableScale(
                              onTap: () => context.push(
                                '/circles/$circleId/albums/${list[i].id}'
                                '?title=${Uri.encodeComponent(list[i].title)}',
                              ),
                              child: SurfaceCard(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 52,
                                      height: 52,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            AppColors.terracottaSoft,
                                            AppColors.terracotta,
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                      child: const Icon(
                                        Icons.photo_library_outlined,
                                        color: AppColors.ivoryStrong,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            list[i].title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${list[i].itemCount} média'
                                            '${list[i].itemCount > 1 ? 's' : ''}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .outline,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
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

/// Carte du stockage utilisé (quota indicatif Premium : 250 Go).
class _StorageCard extends StatelessWidget {
  const _StorageCard({required this.usage});

  final int? usage;

  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes o';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(0)} Ko';
    }
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} Mo';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} Go';
  }

  @override
  Widget build(BuildContext context) {
    const quota = 250 * 1024 * 1024 * 1024;
    final used = usage ?? 0;
    final ratio = (used / quota).clamp(0.0, 1.0);
    final colors = Theme.of(context).colorScheme;

    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.cloud_outlined, size: 20, color: colors.primary),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  usage == null
                      ? 'Stockage du cercle'
                      : '${formatBytes(used)} utilisés',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              Text(
                'sur 250 Go',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio == 0 ? 0.01 : ratio,
              minHeight: 7,
              backgroundColor: colors.surfaceContainerHigh,
              valueColor: AlwaysStoppedAnimation(colors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
