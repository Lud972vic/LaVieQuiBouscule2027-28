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
import '../../l10n/app_localizations.dart';
import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import '../family/circle_detail_screen.dart' show circleNameProvider;
import '../premium/premium_gate.dart';
import '../tours/guided_tour.dart';
import 'circle_export_service.dart';
import 'album_comments_sheet.dart';
import 'memories_repository.dart';

class AlbumsScreen extends ConsumerStatefulWidget {
  const AlbumsScreen({super.key, required this.circleId});

  final String circleId;

  @override
  ConsumerState<AlbumsScreen> createState() => _AlbumsScreenState();
}

class _AlbumsScreenState extends ConsumerState<AlbumsScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  bool _favoritesOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _createAlbum(BuildContext context, WidgetRef ref) async {
    if (!await ensurePremium(context, ref)) return;
    if (!context.mounted) return;
    var title = '';
    var description = '';
    final created = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.photo_album_outlined, size: 34),
        title: Text(AppLocalizations.of(context)!.albumsNew),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Titre de l’album',
                hintText: 'Ex. Vacances 2026',
                prefixIcon: Icon(Icons.title_rounded),
              ),
              onChanged: (value) => title = value,
            ),
            const SizedBox(height: 10),
            TextField(
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Description (facultatif)',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
              onChanged: (value) => description = value,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, title),
            child: Text(AppLocalizations.of(context)!.albumsCreate),
          ),
        ],
      ),
    );
    if (created == null || created.trim().isEmpty || !context.mounted) return;

    try {
      final albumId = await ref.read(memoriesRepositoryProvider).createAlbum(
            circleId: widget.circleId,
            title: created,
            description: description,
          );
      if (!context.mounted) return;
      ref.invalidate(albumsProvider(widget.circleId));
      context.push(
        '/circles/${widget.circleId}/albums/$albumId?title=${Uri.encodeComponent(created)}',
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.albumsCreateError)),
        );
      }
    }
  }

  Future<void> _toggleFavorite(
    BuildContext context,
    WidgetRef ref,
    AlbumInfo album,
  ) async {
    if (!await ensurePremium(context, ref)) return;
    if (!context.mounted) return;
    try {
      await ref.read(memoriesRepositoryProvider).toggleAlbumFavorite(album.id);
      ref.invalidate(albumsProvider(album.circleId));
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Favori impossible.')),
        );
      }
    }
  }

  void _openComments(
    BuildContext context,
    WidgetRef ref,
    AlbumInfo album,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => AlbumCommentsSheet(
        albumId: album.id,
        circleId: album.circleId,
        title: album.title,
      ),
    ).then((_) {
      ref.invalidate(albumsProvider(album.circleId));
    });
  }

  Future<void> _renameAlbum(
    BuildContext context,
    WidgetRef ref,
    AlbumInfo album,
  ) async {
    var title = album.title;
    var description = album.description ?? '';
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.edit_outlined, size: 30),
        title: const Text('Modifier l’album'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              initialValue: album.title,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Titre de l’album',
                prefixIcon: Icon(Icons.title_rounded),
              ),
              onChanged: (value) => title = value,
            ),
            const SizedBox(height: 10),
            TextFormField(
              initialValue: album.description ?? '',
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Description (facultatif)',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
              onChanged: (value) => description = value,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    if (saved != true || title.trim().isEmpty || !context.mounted) return;
    try {
      await ref.read(memoriesRepositoryProvider).updateAlbumDetails(
            albumId: album.id,
            title: title,
            description: description,
          );
      ref.invalidate(albumsProvider(album.circleId));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Album modifié.')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Modification impossible.')),
        );
      }
    }
  }

  Future<void> _deleteAlbum(
    BuildContext context,
    WidgetRef ref,
    AlbumInfo album,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.delete_outline_rounded, size: 34),
        title: const Text('Supprimer l’album ?'),
        content: Text(
          '« ${album.title} » sera supprimé. Les fichiers restent dans le '
          'stockage du cercle.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(memoriesRepositoryProvider).deleteAlbum(album.id);
      ref.invalidate(albumsProvider(album.circleId));
      ref.invalidate(circleStorageProvider(album.circleId));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Album supprimé.')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Suppression impossible.')),
        );
      }
    }
  }

  Future<void> _exportCircle(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.archive_outlined, size: 34),
        title: const Text('Exporter les souvenirs ?'),
        content: Text(
          '${AppLocalizations.of(context)!.albumsExportBody} '
          '(transcript HTML pour le chat). Cela peut prendre du temps.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Exporter'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final progress = ValueNotifier<String>(AppLocalizations.of(context)!.albumsExportProgress);
    var dialogOpen = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ExportProgressDialog(progress: progress),
    ).then((_) => dialogOpen = false);

    try {
      final circleName =
          ref.read(circleNameProvider(widget.circleId)).value ?? 'cercle';
      final result = await ref
          .read(circleExportServiceProvider)
          .export(
            circleId: widget.circleId,
            circleName: circleName,
            onProgress: (step) => progress.value = step,
          );
      if (!context.mounted) return;
      if (dialogOpen) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppLocalizations.of(context)!.albumsExportDone(result.files, '')} '
            '${result.albums} albums, ${result.memories} souvenirs, '
            '${result.documents} documents, ${result.messages} messages.',
          ),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      if (dialogOpen) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Export impossible.')),
      );
    } finally {
      Future<void>.delayed(
        const Duration(milliseconds: 400),
        progress.dispose,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final albums = ref.watch(albumsProvider(widget.circleId));
    final storage = ref.watch(circleStorageProvider(widget.circleId));

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: SoftBackButton(fallbackLocation: '/circles/${widget.circleId}'),
        ),
        leadingWidth: 64,
        title: Text(AppLocalizations.of(context)!.albumsTitle),
        actions: [
          IconButton(
            tooltip: AppLocalizations.of(context)!.albumsExport,
            onPressed: () => _exportCircle(context, ref),
            icon: const Icon(Icons.archive_outlined),
          ),
        ],
      ),
      floatingActionButton: TourAnchor(
        id: 'albums_create',
        child: FloatingActionButton.extended(
        onPressed: () => _createAlbum(context, ref),
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: Text(AppLocalizations.of(context)!.albumsNew),
        ),
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(albumsProvider(widget.circleId));
              ref.invalidate(circleStorageProvider(widget.circleId));
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
              children: [
                PageIntro(
                  eyebrow: 'Souvenirs de famille',
                  title: 'Les albums\ndu cercle',
                  subtitle:
                      AppLocalizations.of(context)!.albumsIntroLine,
                  trailing: albums.hasValue
                      ? StatusPill(
                          label: '${albums.value!.length}',
                          icon: Icons.photo_library_outlined,
                          tone: PillTone.success,
                        )
                      : null,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Rechercher un album…',
                    isDense: true,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Effacer la recherche',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    ChoiceChip(
                      label: Text(AppLocalizations.of(context)!.albumsAll),
                      selected: !_favoritesOnly,
                      onSelected: (_) =>
                          setState(() => _favoritesOnly = false),
                    ),
                    const SizedBox(width: 6),
                    ChoiceChip(
                      avatar: Icon(
                        Icons.favorite_rounded,
                        size: 16,
                        color: _favoritesOnly
                            ? Theme.of(context).colorScheme.error
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      label: Text(AppLocalizations.of(context)!.albumsFavorites),
                      selected: _favoritesOnly,
                      onSelected: (value) =>
                          setState(() => _favoritesOnly = value),
                    ),
                  ],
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
                                AppLocalizations.of(context)!.albumsOurStorySubtitle,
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
                          tooltip: AppLocalizations.of(context)!.albumsOurStory,
                          onPressed: () =>
                              context.push('/circles/${widget.circleId}/story'),
                          icon: const Icon(Icons.arrow_forward_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SectionHeader(
                  eyebrow: AppLocalizations.of(context)!.albumsSectionEyebrow,
                  title: AppLocalizations.of(context)!.albumsSectionTitle,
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
                    onRetry: () => ref.invalidate(albumsProvider(widget.circleId)),
                  ),
                  data: (list) {
                    final query = _query.trim().toLowerCase();
                    final visible = list.where((album) {
                      final textOk = query.isEmpty ||
                          album.title.toLowerCase().contains(query) ||
                          (album.description?.toLowerCase().contains(query) ??
                              false);
                      return textOk && (!_favoritesOnly || album.isFavorite);
                    }).toList();
                    if (visible.isEmpty) {
                      return EmptyState(
                        icon: Icons.photo_album_outlined,
                        title: list.isEmpty
                            ? 'Aucun album pour l’instant'
                            : AppLocalizations.of(context)!.albumsNoResult,
                        message: list.isEmpty
                            ? AppLocalizations.of(context)!.albumsCreateFirst
                            : AppLocalizations.of(context)!.albumsTryOther,
                        actionLabel:
                            list.isEmpty ? AppLocalizations.of(context)!.albumsCreateAlbum : null,
                        onAction: list.isEmpty
                            ? () => _createAlbum(context, ref)
                            : null,
                      );
                    }
                    return Column(
                      children: [
                        for (var i = 0; i < visible.length; i++) ...[
                          FadeSlideIn(
                            delay: Duration(milliseconds: 40 * i),
                            child: PressableScale(
                              onTap: () => context.push(
                                '/circles/${widget.circleId}/albums/${visible[i].id}'
                                '?title=${Uri.encodeComponent(visible[i].title)}',
                              ),
                              child: SurfaceCard(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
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
                                            visible[i].title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            AppLocalizations.of(context)!.albumsMediaCount(visible[i].itemCount),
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
                                    PopupMenuButton<String>(
                                      tooltip: 'Actions de l’album',
                                      icon: Icon(
                                        Icons.more_vert_rounded,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .outline,
                                      ),
                                      onSelected: (value) {
                                        if (value == 'rename') {
                                          _renameAlbum(
                                            context,
                                            ref,
                                            visible[i],
                                          );
                                        } else if (value == 'delete') {
                                          _deleteAlbum(
                                            context,
                                            ref,
                                            visible[i],
                                          );
                                        }
                                      },
                                      itemBuilder: (_) => const [
                                        PopupMenuItem(
                                          value: 'rename',
                                          child: Text('Modifier l’album'),
                                        ),
                                        PopupMenuItem(
                                          value: 'delete',
                                          child: Text('Supprimer l’album'),
                                        ),
                                      ],
                                    ),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .outline,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    _AlbumSocialPill(
                                      icon: visible[i].isFavorite
                                          ? Icons.favorite_rounded
                                          : Icons.favorite_border_rounded,
                                      label: AppLocalizations.of(context)!.albumsLike,
                                      count: visible[i].favoriteCount,
                                      active: visible[i].isFavorite,
                                      activeColor: Theme.of(context)
                                          .colorScheme
                                          .error,
                                      onTap: () => _toggleFavorite(
                                        context,
                                        ref,
                                        visible[i],
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    _AlbumSocialPill(
                                      icon: Icons.chat_bubble_outline_rounded,
                                      label: AppLocalizations.of(context)!.albumsComment,
                                      count: visible[i].commentCount,
                                      onTap: () => _openComments(
                                        context,
                                        ref,
                                        visible[i],
                                      ),
                                    ),
                                  ],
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

/// Petit bouton favori / commentaires d'un album.
class _AlbumSocialPill extends StatelessWidget {
  const _AlbumSocialPill({
    required this.icon,
    required this.label,
    required this.count,
    required this.onTap,
    this.active = false,
    this.activeColor,
  });

  final IconData icon;
  final String label;
  final int count;
  final VoidCallback onTap;
  final bool active;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tone = active ? (activeColor ?? colors.primary) : colors.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active
              ? tone.withValues(alpha: 0.12)
              : colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              key: ValueKey('${active}_$count'),
              tween: Tween(begin: active ? 0.75 : 0.92, end: 1),
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Icon(icon, size: 16, color: tone),
            ),
            const SizedBox(width: 5),
            Text(
              count > 0 ? '$label · $count' : label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: tone,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Commentaires d'un album, dans une feuille modale.
/// Modale bloquante affichant l'étape d'export en cours.
class _ExportProgressDialog extends StatelessWidget {
  const _ExportProgressDialog({required this.progress});

  final ValueNotifier<String> progress;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ValueListenableBuilder<String>(
                valueListenable: progress,
                builder: (context, value, _) => Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
          ],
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
                      : AppLocalizations.of(context)!.albumsStorageUsed(formatBytes(used)),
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
