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
import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import 'memories_repository.dart';

class StoryScreen extends ConsumerStatefulWidget {
  const StoryScreen({super.key, required this.circleId});

  final String circleId;

  @override
  ConsumerState<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends ConsumerState<StoryScreen> {
  int? _yearFilter;

  Future<void> _addMemory() async {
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
      builder: (_) => _MemoryDetailDialog(memory: memory),
    );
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
        title: const Text('Notre histoire'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addMemory,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Ajouter un souvenir'),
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
                        title: 'Aucun souvenir pour l’instant',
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
                final filtered = _yearFilter == null
                    ? list
                    : list
                        .where(
                          (m) =>
                              (m.memoryDate ?? m.createdAt).year ==
                              _yearFilter,
                        )
                        .toList();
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
                      title: 'Notre histoire',
                      subtitle:
                          '${list.length} souvenir${list.length > 1 ? 's' : ''} '
                          'partagé${list.length > 1 ? 's' : ''} par le cercle.',
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: const Text('Toutes'),
                              selected: _yearFilter == null,
                              onSelected: (_) =>
                                  setState(() => _yearFilter = null),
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
                        icon: Icons.event_outlined,
                        title: 'Aucun souvenir pour $_yearFilter',
                        message:
                            'Choisissez une autre année ou ajoutez un souvenir.',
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
  });

  final MemoryInfo memory;
  final bool wide;
  final bool alignRight;
  final Duration delay;
  final VoidCallback onTap;
  final VoidCallback onDelete;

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
  });

  final MemoryInfo memory;
  final VoidCallback onTap;
  final VoidCallback onDelete;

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
          ],
        ),
      ),
    );
  }
}

/// Lecture complète d'un souvenir dans une modale.
class _MemoryDetailDialog extends StatelessWidget {
  const _MemoryDetailDialog({required this.memory});

  final MemoryInfo memory;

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
            ],
          ),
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
