/// « Notre histoire » : souvenirs datés d'un cercle (Phase 4, D-46).
///
/// Route : `/circles/:circleId/story`. Chaque souvenir a un titre, une date,
/// un récit et éventuellement une photo. Tout membre peut en ajouter.
library;

import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import '../premium/premium_gate.dart';
import '../tours/guided_tour.dart';
import 'memories_repository.dart';

class StoryScreen extends ConsumerStatefulWidget {
  const StoryScreen({super.key, required this.circleId});

  final String circleId;

  @override
  ConsumerState<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends ConsumerState<StoryScreen> {
  int? _yearFilter;
  final _searchController = TextEditingController();
  String _query = '';
  bool _favoritesOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _addMemory() async {
    if (!await ensurePremium(context, ref)) return;
    if (!mounted) return;
    final draft = await showDialog<_MemoryDraft>(
      context: context,
      builder: (_) => const _MemoryDialog(),
    );
    if (draft == null || !mounted) return;

    try {
      final repo = ref.read(memoriesRepositoryProvider);
      String? assetId;
      if (draft.bytes != null) {
        assetId = await repo.uploadMedia(
          bytes: draft.bytes!,
          fileName: draft.fileName ?? 'souvenir.jpg',
          mimeType: draft.mime ?? 'image/jpeg',
          kind: 'image',
        );
      }
      await repo.createMemory(
        circleId: widget.circleId,
        title: draft.title,
        story: draft.story,
        memoryDate: draft.date,
        mediaAssetId: assetId,
      );
      if (!mounted) return;
      ref.invalidate(memoriesProvider(widget.circleId));
      ref.invalidate(circleStorageProvider(widget.circleId));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ajout impossible : $error')),
        );
      }
    }
  }

  Future<void> _delete(MemoryInfo memory) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer ce souvenir ?'),
        content: Text('« ${memory.title} » sera supprimé pour tout le cercle.'),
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
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(memoriesRepositoryProvider).deleteMemory(memory.id);
      ref.invalidate(memoriesProvider(widget.circleId));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Suppression impossible.')),
        );
      }
    }
  }

  void _openMemory(MemoryInfo memory) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _MemoryDetailDialog(
        memory: memory,
        onFavorite: () => _toggleFavorite(memory),
        onComments: () {
          Navigator.pop(dialogContext);
          _openComments(memory);
        },
      ),
    );
  }

  Future<void> _toggleFavorite(MemoryInfo memory) async {
    if (!await ensurePremium(context, ref)) return;
    if (!mounted) return;
    try {
      await ref
          .read(memoriesRepositoryProvider)
          .toggleMemoryFavorite(memory.id);
      if (mounted) ref.invalidate(memoriesProvider(widget.circleId));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Favori impossible.')),
        );
      }
    }
  }

  void _openComments(MemoryInfo memory) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _CommentsSheet(memory: memory),
    ).then((_) {
      if (mounted) ref.invalidate(memoriesProvider(widget.circleId));
    });
  }

  @override
  Widget build(BuildContext context) {
    final memories = ref.watch(memoriesProvider(widget.circleId));

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: SoftBackButton(
            fallbackLocation: '/circles/${widget.circleId}/albums',
          ),
        ),
        leadingWidth: 64,
        title: Text(AppLocalizations.of(context)!.storyTitle),
      ),
      floatingActionButton: TourAnchor(
        id: 'story_add',
        child: FloatingActionButton.extended(
        onPressed: _addMemory,
        icon: const Icon(Icons.add_rounded),
        label: Text(AppLocalizations.of(context)!.storyAdd),
        ),
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: RefreshIndicator(
            onRefresh: () async =>
                ref.invalidate(memoriesProvider(widget.circleId)),
            child: memories.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(20),
                child: SkeletonList(count: 3, padding: EdgeInsets.zero),
              ),
              error: (_, _) => Padding(
                padding: const EdgeInsets.all(20),
                child: ErrorState(
                  message: 'Impossible de charger Notre histoire.',
                  onRetry: () =>
                      ref.invalidate(memoriesProvider(widget.circleId)),
                ),
              ),
              data: (list) {
                if (list.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    children: [
                      PageIntro(
                        eyebrow: 'Mémoire familiale',
                        title: 'Racontez\nvotre histoire',
                        subtitle:
                            'Un récit, une anecdote, un événement : chaque '
                            'souvenir daté construit la mémoire du cercle.',
                      ),
                      const SizedBox(height: 24),
                      EmptyState(
                        icon: Icons.auto_stories_outlined,
                        title: AppLocalizations.of(context)!.storyEmpty,
                        message:
                            'Ajoutez le premier récit familial avec le bouton '
                            'ci-dessous.',
                        actionLabel: 'Ajouter un souvenir',
                        onAction: _addMemory,
                      ),
                    ],
                  );
                }

                final years = list
                    .map((m) => (m.memoryDate ?? m.createdAt).year)
                    .toSet()
                    .toList()
                  ..sort((a, b) => b.compareTo(a));
                final filtered = list.where((memory) {
                  final date = memory.memoryDate ?? memory.createdAt;
                  final yearOk =
                      _yearFilter == null || date.year == _yearFilter;
                  final favoriteOk = !_favoritesOnly || memory.isFavorite;
                  final query = _query.trim().toLowerCase();
                  final textOk = query.isEmpty ||
                      memory.title.toLowerCase().contains(query) ||
                      (memory.story?.toLowerCase().contains(query) ?? false);
                  return yearOk && favoriteOk && textOk;
                }).toList();
                final groups = <int, List<MemoryInfo>>{};
                for (final memory in filtered) {
                  final year = (memory.memoryDate ?? memory.createdAt).year;
                  groups.putIfAbsent(year, () => []).add(memory);
                }
                final groupYears = groups.keys.toList()
                  ..sort((a, b) => b.compareTo(a));
                final wide = MediaQuery.sizeOf(context).width >= 720;
                var entryIndex = 0;

                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
                  children: [
                    PageIntro(
                      eyebrow: 'Mémoire familiale',
                      title: AppLocalizations.of(context)!.storyTitle,
                      subtitle:
                          '${filtered.length} souvenir'
                          '${filtered.length > 1 ? 's' : ''} '
                          'affiché${filtered.length > 1 ? 's' : ''} sur '
                          '${list.length}.',
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      decoration: InputDecoration(
                        hintText: 'Rechercher un souvenir…',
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
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(AppLocalizations.of(context)!.storyAll),
                              selected: _yearFilter == null,
                              onSelected: (_) =>
                                  setState(() => _yearFilter = null),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              avatar: Icon(
                                Icons.favorite_rounded,
                                size: 16,
                                color: _favoritesOnly
                                    ? Theme.of(context).colorScheme.error
                                    : Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                              ),
                              label: Text(AppLocalizations.of(context)!.storyFavorites),
                              selected: _favoritesOnly,
                              onSelected: (value) =>
                                  setState(() => _favoritesOnly = value),
                            ),
                          ),
                          for (final year in years)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text('$year'),
                                selected: _yearFilter == year,
                                onSelected: (_) =>
                                    setState(() => _yearFilter = year),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (filtered.isEmpty)
                      EmptyState(
                        icon: Icons.search_off_rounded,
                        title: AppLocalizations.of(context)!.storyNoResult,
                        message:
                            'Essayez un autre mot, une autre année, ou '
                            'désactivez le filtre « Favoris ».',
                      ),
                    for (final year in groupYears) ...[
                      _TimelineYearHeader(
                        year: year,
                        count: groups[year]!.length,
                      ),
                      const SizedBox(height: 6),
                      for (final memory in groups[year]!) ...[
                        _TimelineEntry(
                          memory: memory,
                          wide: wide,
                          alignRight: entryIndex.isEven,
                          delay: Duration(milliseconds: 40 * (entryIndex++)),
                          onTap: () => _openMemory(memory),
                          onDelete: () => _delete(memory),
                          onFavorite: () => _toggleFavorite(memory),
                          onComments: () => _openComments(memory),
                        ),
                      ],
                      const SizedBox(height: 10),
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

class _TimelineYearHeader extends StatelessWidget {
  const _TimelineYearHeader({required this.year, required this.count});

  final int year;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 6),
      child: Row(
        children: [
          Text(
            '$year',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: colors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 1,
              color: colors.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(width: 10),
          StatusPill(label: '$count', tone: PillTone.neutral),
        ],
      ),
    );
  }
}

/// Une entrée de la timeline : ligne verticale, point et carte.
class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({
    required this.memory,
    required this.wide,
    required this.alignRight,
    required this.delay,
    required this.onTap,
    required this.onDelete,
    required this.onFavorite,
    required this.onComments,
  });

  final MemoryInfo memory;
  final bool wide;
  final bool alignRight;
  final Duration delay;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onFavorite;
  final VoidCallback onComments;

  Widget _line() {
    return Container(
      width: 2,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.terracotta.withValues(alpha: 0.5),
            AppColors.sage,
          ],
        ),
      ),
    );
  }

  Widget _dot() {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: AppColors.terracotta,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.ivoryStrong, width: 3),
        boxShadow: [
          BoxShadow(
            color: AppColors.terracotta.withValues(alpha: 0.3),
            blurRadius: 8,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final card = Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: FadeSlideIn(
        delay: delay,
        offset: Offset(alignRight ? 0.03 : -0.03, 0.02),
        child: _TimelineCard(
          memory: memory,
          onTap: onTap,
          onDelete: onDelete,
          onFavorite: onFavorite,
          onComments: onComments,
        ),
      ),
    );

    if (!wide) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 30,
              child: Column(
                children: [
                  const SizedBox(height: 5),
                  _dot(),
                  Expanded(child: _line()),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: card),
          ],
        ),
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: alignRight ? const SizedBox.shrink() : card),
          SizedBox(
            width: 44,
            child: Column(
              children: [
                const SizedBox(height: 5),
                _dot(),
                Expanded(child: _line()),
              ],
            ),
          ),
          Expanded(child: alignRight ? card : const SizedBox.shrink()),
        ],
      ),
    );
  }
}

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({
    required this.memory,
    required this.onTap,
    required this.onDelete,
    required this.onFavorite,
    required this.onComments,
  });

  final MemoryInfo memory;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onFavorite;
  final VoidCallback onComments;

  String get _dateLabel {
    final date = memory.memoryDate ?? memory.createdAt;
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final media = memory.media;

    return PressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: SurfaceCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusPill(
                  label: _dateLabel,
                  icon: Icons.event_outlined,
                  tone: PillTone.accent,
                ),
                const Spacer(),
                PopupMenuButton<String>(
                  tooltip: 'Actions du souvenir',
                  icon: const Icon(Icons.more_horiz_rounded, size: 20),
                  onSelected: (value) {
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline_rounded, size: 19),
                          SizedBox(width: 10),
                          Text('Supprimer'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              memory.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (memory.story != null) ...[
              const SizedBox(height: 5),
              Text(
                memory.story!,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
            ],
            if (media != null) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: media.isImage && media.signedUrl.isNotEmpty
                    ? Image.network(
                        media.signedUrl,
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      )
                    : Container(
                        height: 84,
                        width: double.infinity,
                        color: colors.surfaceContainerHigh,
                        child: const Icon(Icons.videocam_outlined, size: 36),
                      ),
              ),
            ],
            if (media?.ownerName != null) ...[
              const SizedBox(height: 6),
              Text(
                'Ajouté par ${media!.ownerName}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.outline,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                _SocialButton(
                  icon: memory.isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  label: memory.favoriteCount,
                  text: 'J’aime',
                  active: memory.isFavorite,
                  activeColor: colors.error,
                  tooltip: memory.isFavorite
                      ? 'Retirer des favoris'
                      : 'Ajouter aux favoris',
                  onTap: onFavorite,
                ),
                const SizedBox(width: 6),
                _SocialButton(
                  icon: Icons.chat_bubble_outline_rounded,
                  label: memory.commentCount,
                  text: 'Commenter',
                  tooltip: AppLocalizations.of(context)!.storyComments,
                  onTap: onComments,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Petit bouton social (favori / commentaires) avec compteur.
class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.icon,
    required this.label,
    required this.text,
    required this.onTap,
    required this.tooltip,
    this.active = false,
    this.activeColor,
  });

  final IconData icon;
  final int label;
  final String text;
  final VoidCallback onTap;
  final String tooltip;
  final bool active;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tone = active ? (activeColor ?? colors.primary) : colors.onSurfaceVariant;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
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
              Icon(icon, size: 16, color: tone),
              const SizedBox(width: 5),
              Text(
                label > 0 ? '$text · $label' : text,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: tone,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lecture complète d'un souvenir dans une modale.
class _MemoryDetailDialog extends StatelessWidget {
  const _MemoryDetailDialog({
    required this.memory,
    required this.onFavorite,
    required this.onComments,
  });

  final MemoryInfo memory;
  final VoidCallback onFavorite;
  final VoidCallback onComments;

  String get _dateLabel {
    final date = memory.memoryDate ?? memory.createdAt;
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final media = memory.media;
    final height = MediaQuery.sizeOf(context).height * 0.8;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: SizedBox(
          height: height,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 6, 8),
                child: Row(
                  children: [
                    StatusPill(
                      label: _dateLabel,
                      icon: Icons.event_outlined,
                      tone: PillTone.accent,
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Fermer',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: colors.outlineVariant),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        memory.title,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      if (memory.story != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          memory.story!,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: colors.onSurfaceVariant,
                                height: 1.65,
                              ),
                        ),
                      ],
                      if (media != null) ...[
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: media.isImage && media.signedUrl.isNotEmpty
                              ? Image.network(
                                  media.signedUrl,
                                  width: double.infinity,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) =>
                                      const SizedBox.shrink(),
                                )
                              : Container(
                                  height: 140,
                                  color: colors.surfaceContainerHigh,
                                  child: const Center(
                                    child: Icon(
                                      Icons.videocam_outlined,
                                      size: 44,
                                    ),
                                  ),
                                ),
                        ),
                      ],
                      if (media?.ownerName != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Ajouté par ${media!.ownerName}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.outline),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Divider(height: 1, color: colors.outlineVariant),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
                child: Row(
                  children: [
                    TextButton.icon(
                      onPressed: onFavorite,
                      icon: Icon(
                        memory.isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 18,
                      ),
                      label: Text(
                        memory.isFavorite
                            ? 'Retirer des favoris'
                            : 'J’aime',
                      ),
                    ),
                    const SizedBox(width: 4),
                    TextButton.icon(
                      onPressed: onComments,
                      icon: const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 18,
                      ),
                      label: Text(
                        memory.commentCount > 0
                            ? 'Commenter · ${memory.commentCount}'
                            : 'Commenter',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Commentaires d'un souvenir, dans une feuille modale.
class _CommentsSheet extends ConsumerStatefulWidget {
  const _CommentsSheet({required this.memory});

  final MemoryInfo memory;

  @override
  ConsumerState<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends ConsumerState<_CommentsSheet> {
  final _controller = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final body = _controller.text.trim();
    if (body.isEmpty || _sending) return;
    if (!await ensurePremium(context, ref)) return;
    if (!mounted) return;
    setState(() => _sending = true);
    try {
      await ref.read(memoriesRepositoryProvider).addMemoryComment(
            memoryId: widget.memory.id,
            body: body,
          );
      _controller.clear();
      ref.invalidate(memoryCommentsProvider(widget.memory.id));
      ref.invalidate(memoriesProvider(widget.memory.circleId));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Commentaire impossible.')),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _deleteComment(MemoryComment comment) async {
    try {
      await ref.read(memoriesRepositoryProvider).deleteMemoryComment(comment.id);
      ref.invalidate(memoryCommentsProvider(widget.memory.id));
      ref.invalidate(memoriesProvider(widget.memory.circleId));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Suppression impossible.')),
        );
      }
    }
  }

  String _time(DateTime date) {
    final local = date.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')} · '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final comments = ref.watch(memoryCommentsProvider(widget.memory.id));
    final colors = Theme.of(context).colorScheme;
    final height = MediaQuery.sizeOf(context).height * 0.72;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SizedBox(
        height: height,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 8, 8),
              child: Row(
                children: [
                  Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 20,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Commentaires · ${widget.memory.title}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fermer',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: colors.outlineVariant),
            Expanded(
              child: comments.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (_, _) => Center(
                  child: Text(
                    'Impossible de charger les commentaires.',
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                ),
                data: (list) {
                  if (list.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Aucun commentaire pour l’instant. '
                          'Soyez le premier à réagir.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final comment = list[index];
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          UserAvatar(
                            name: comment.authorName,
                            imageUrl: comment.authorAvatarUrl,
                            size: 34,
                            seed: comment.authorName.hashCode,
                            circular: true,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        comment.authorName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      _time(comment.createdAt),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(color: colors.outline),
                                    ),
                                    const Spacer(),
                                    if (comment.isMine)
                                      IconButton(
                                        tooltip: 'Supprimer le commentaire',
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () =>
                                            _deleteComment(comment),
                                        icon: Icon(
                                          Icons.delete_outline_rounded,
                                          size: 17,
                                          color: colors.error,
                                        ),
                                      ),
                                  ],
                                ),
                                Text(
                                  comment.body,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(height: 1.45),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
            Divider(height: 1, color: colors.outlineVariant),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Écrire un commentaire…',
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Envoyer',
                    onPressed: _sending ? null : _send,
                    icon: _sending
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_rounded, size: 19),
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

class _MemoryDraft {
  const _MemoryDraft({
    required this.title,
    this.story,
    this.date,
    this.bytes,
    this.fileName,
    this.mime,
  });

  final String title;
  final String? story;
  final DateTime? date;
  final Uint8List? bytes;
  final String? fileName;
  final String? mime;
}

class _MemoryDialog extends StatefulWidget {
  const _MemoryDialog();

  @override
  State<_MemoryDialog> createState() => _MemoryDialogState();
}

class _MemoryDialogState extends State<_MemoryDialog> {
  final _titleController = TextEditingController();
  final _storyController = TextEditingController();
  DateTime? _date;
  Uint8List? _bytes;
  String? _fileName;
  String? _mime;

  @override
  void dispose() {
    _titleController.dispose();
    _storyController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final files = await FilePicker.pickFiles(
      type: FileType.image,
    );
    final file = files.firstOrNull;
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _bytes = bytes;
      _fileName = file.name;
      _mime = file.name.toLowerCase().endsWith('.png')
          ? 'image/png'
          : 'image/jpeg';
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(Icons.auto_stories_outlined, size: 34),
      title: const Text('Nouveau souvenir'),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _titleController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Titre',
                  hintText: 'Ex. Le premier été à Belle-Île',
                  prefixIcon: Icon(Icons.title_rounded),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _storyController,
                maxLines: 5,
                minLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Récit (facultatif)',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.event_outlined, size: 18),
                    label: Text(
                      _date == null
                          ? 'Choisir une date'
                          : '${_date!.day.toString().padLeft(2, '0')}/'
                              '${_date!.month.toString().padLeft(2, '0')}/'
                              '${_date!.year}',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickPhoto,
                      icon: const Icon(Icons.photo_outlined, size: 18),
                      label: Text(
                        _bytes == null ? 'Ajouter une photo' : 'Photo choisie',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () {
            if (_titleController.text.trim().isEmpty) return;
            Navigator.pop(
              context,
              _MemoryDraft(
                title: _titleController.text.trim(),
                story: _storyController.text.trim().isEmpty
                    ? null
                    : _storyController.text.trim(),
                date: _date,
                bytes: _bytes,
                fileName: _fileName,
                mime: _mime,
              ),
            );
          },
          child: const Text('Ajouter'),
        ),
      ],
    );
  }
}
