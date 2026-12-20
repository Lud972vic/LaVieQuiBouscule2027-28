/// Détail d'un album : grille de médias, ajout de photos/vidéos, export ZIP.
///
/// Route : `/circles/:circleId/albums/:albumId?title=...`.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import '../premium/premium_gate.dart';
import 'memories_repository.dart';

class AlbumDetailScreen extends ConsumerStatefulWidget {
  const AlbumDetailScreen({
    super.key,
    required this.circleId,
    required this.albumId,
    required this.title,
  });

  final String circleId;
  final String albumId;
  final String title;

  @override
  ConsumerState<AlbumDetailScreen> createState() => _AlbumDetailScreenState();
}

class _AlbumDetailScreenState extends ConsumerState<AlbumDetailScreen> {
  bool _busy = false;
  late String _title;

  @override
  void initState() {
    super.initState();
    _title = widget.title;
    if (_title.trim().isEmpty || _title == 'Album') {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadAlbumTitle());
    }
  }

  Future<void> _loadAlbumTitle() async {
    try {
      final albums = await ref
          .read(memoriesRepositoryProvider)
          .fetchAlbums(widget.circleId);
      for (final album in albums) {
        if (album.id == widget.albumId) {
          if (mounted) setState(() => _title = album.title);
          return;
        }
      }
    } catch (_) {
      // Le titre reste « Album » si l'album n'est pas accessible.
    }
  }

  Future<void> _addMedia() async {
    if (_busy) return;
    if (!await ensurePremium(context, ref)) return;
    if (!mounted) return;
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const [
        'jpg', 'jpeg', 'png', 'gif', 'webp', 'heic',
        'mp4', 'mov', 'webm', 'm4v',
      ],
    );
    if (files.isEmpty || !mounted) return;

    setState(() => _busy = true);
    try {
      final repo = ref.read(memoriesRepositoryProvider);
      for (final file in files) {
        final bytes = await file.readAsBytes();
        final name = file.name;
        final ext = name.contains('.') ? name.split('.').last.toLowerCase() : '';
        final kind = const ['mp4', 'mov', 'webm', 'm4v'].contains(ext)
            ? 'video'
            : 'image';
        final mime = switch (ext) {
          'jpg' || 'jpeg' => 'image/jpeg',
          'png' => 'image/png',
          'gif' => 'image/gif',
          'webp' => 'image/webp',
          'heic' => 'image/heic',
          'mov' => 'video/quicktime',
          'webm' => 'video/webm',
          _ => 'video/mp4',
        };
        final assetId = await repo.uploadMedia(
          bytes: bytes,
          fileName: name,
          mimeType: mime,
          kind: kind,
        );
        await repo.addMediaToAlbum(
          albumId: widget.albumId,
          mediaAssetId: assetId,
        );
      }
      if (!mounted) return;
      ref.invalidate(albumItemsProvider(widget.albumId));
      ref.invalidate(albumsProvider(widget.circleId));
      ref.invalidate(circleStorageProvider(widget.circleId));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ajout impossible : $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _export(List<AlbumItem> items) async {
    if (_busy || items.isEmpty) return;
    setState(() => _busy = true);
    try {
      final archive = Archive();
      final manifest = <Map<String, dynamic>>[];
      for (final item in items) {
        final response = await http.get(Uri.parse(item.media.signedUrl));
        if (response.statusCode != 200) continue;
        archive.addFile(
          ArchiveFile(
            item.media.fileName,
            response.bodyBytes.length,
            response.bodyBytes,
          ),
        );
        manifest.add({
          'fichier': item.media.fileName,
          'legende': item.caption,
          'type': item.media.kind,
          'ajoute_le': item.createdAt.toIso8601String(),
        });
      }
      final json = const JsonEncoder.withIndent('  ').convert({
        'album': widget.title,
        'exporte_le': DateTime.now().toIso8601String(),
        'medias': manifest,
      });
      final bytes = utf8.encode(json);
      archive.addFile(ArchiveFile('album.json', bytes.length, bytes));
      final zip = ZipEncoder().encode(archive);
      await FileSaver.instance.saveFile(
        name: widget.title.replaceAll(RegExp(r'[^\w\-]+'), '_'),
        bytes: Uint8List.fromList(zip),
        fileExtension: 'zip',
        mimeType: MimeType.custom,
        customMimeType: 'application/zip',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Album exporté en ZIP.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Export impossible.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove(AlbumItem item) async {
    try {
      await ref.read(memoriesRepositoryProvider).removeAlbumItem(
            albumId: widget.albumId,
            mediaAssetId: item.mediaAssetId,
          );
      ref.invalidate(albumItemsProvider(widget.albumId));
      ref.invalidate(albumsProvider(widget.circleId));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Retrait impossible.')),
        );
      }
    }
  }

  void _openViewer(List<AlbumItem> items, int index) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (_) => _AlbumViewer(
        items: items,
        initialIndex: index,
        albumTitle: _title,
        onRemove: _remove,
      ),
    );
  }

  Future<void> _renameAlbum() async {
    var title = _title;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.edit_outlined, size: 30),
        title: const Text('Modifier l’album'),
        content: TextFormField(
          initialValue: _title,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Titre de l’album',
            prefixIcon: Icon(Icons.title_rounded),
          ),
          onChanged: (value) => title = value,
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
    if (saved != true || title.trim().isEmpty || !mounted) return;
    try {
      await ref.read(memoriesRepositoryProvider).renameAlbum(
            albumId: widget.albumId,
            title: title,
          );
      ref.invalidate(albumsProvider(widget.circleId));
      if (mounted) setState(() => _title = title.trim());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Album modifié.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Modification impossible.')),
        );
      }
    }
  }

  Future<void> _deleteAlbum() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.delete_outline_rounded, size: 34),
        title: const Text('Supprimer l’album ?'),
        content: Text(
          '« $_title » sera supprimé. Les fichiers restent dans le stockage '
          'du cercle.',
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
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(memoriesRepositoryProvider).deleteAlbum(widget.albumId);
      ref.invalidate(albumsProvider(widget.circleId));
      ref.invalidate(circleStorageProvider(widget.circleId));
      if (!mounted) return;
      context.go('/circles/${widget.circleId}/albums');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Suppression impossible.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(albumItemsProvider(widget.albumId));

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: SoftBackButton(
            fallbackLocation: '/circles/${widget.circleId}/albums',
          ),
        ),
        leadingWidth: 64,
        title: Text(_title),
        actions: [
          IconButton(
            tooltip: 'Exporter l’album en ZIP',
            onPressed: _busy || (items.value?.isEmpty ?? true)
                ? null
                : () => _export(items.value!),
            icon: const Icon(Icons.archive_outlined),
          ),
          PopupMenuButton<String>(
            tooltip: 'Actions de l’album',
            onSelected: (value) {
              if (value == 'rename') _renameAlbum();
              if (value == 'delete') _deleteAlbum();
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
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _busy ? null : _addMedia,
        icon: _busy
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.add_photo_alternate_outlined),
        label: Text(_busy ? 'Ajout…' : 'Ajouter des médias'),
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: items.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(20),
              child: SkeletonList(count: 2, padding: EdgeInsets.zero),
            ),
            error: (_, _) => Padding(
              padding: const EdgeInsets.all(20),
              child: ErrorState(
                message: 'Impossible de charger l’album.',
                onRetry: () =>
                    ref.invalidate(albumItemsProvider(widget.albumId)),
              ),
            ),
            data: (list) {
              if (list.isEmpty) {
                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    EmptyState(
                      icon: Icons.photo_library_outlined,
                      title: 'Album vide',
                      message:
                          'Ajoutez les photos et vidéos de ce souvenir avec '
                          'le bouton ci-dessous.',
                      actionLabel: 'Ajouter des médias',
                      onAction: _addMedia,
                    ),
                  ],
                );
              }
              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1,
                ),
                itemCount: list.length,
                itemBuilder: (context, index) {
                  final item = list[index];
                  return FadeSlideIn(
                    delay: Duration(milliseconds: 30 * index),
                    child: GestureDetector(
                      onTap: () => _openViewer(list, index),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (item.media.isImage)
                              Image.network(
                                item.media.signedUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHigh,
                                  child: const Icon(Icons.broken_image_outlined),
                                ),
                              )
                            else
                              Container(
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHigh,
                                child: const Icon(
                                  Icons.videocam_outlined,
                                  size: 42,
                                ),
                              ),
                            if (item.caption != null)
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  color: Colors.black.withValues(alpha: 0.45),
                                  child: Text(
                                    item.caption!,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AlbumViewer extends StatefulWidget {
  const _AlbumViewer({
    required this.items,
    required this.initialIndex,
    required this.albumTitle,
    required this.onRemove,
  });

  final List<AlbumItem> items;
  final int initialIndex;
  final String albumTitle;
  final Future<void> Function(AlbumItem item) onRemove;

  @override
  State<_AlbumViewer> createState() => _AlbumViewerState();
}

class _AlbumViewerState extends State<_AlbumViewer> {
  late final PageController _controller;
  late int _index;
  bool _playing = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _controller = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (index < 0 || index >= widget.items.length) return;
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOutCubic,
    );
  }

  void _togglePlay() {
    setState(() => _playing = !_playing);
    _timer?.cancel();
    if (!_playing) return;
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_controller.hasClients) return;
      final next = (_index + 1) % widget.items.length;
      if (next == 0) {
        _controller.jumpToPage(0);
      } else {
        _goTo(next);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.items[_index];
    return Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.albumTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '${_index + 1} / ${widget.items.length}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  IconButton(
                    tooltip: 'Retirer de l’album',
                    onPressed: () async {
                      final navigator = Navigator.of(context);
                      await widget.onRemove(item);
                      if (mounted) navigator.pop();
                    },
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.white70,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fermer',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: widget.items.length,
                onPageChanged: (value) => setState(() => _index = value),
                itemBuilder: (context, index) {
                  final current = widget.items[index];
                  return AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      var delta = 0.0;
                      if (_controller.hasClients &&
                          _controller.position.haveDimensions) {
                        delta =
                            ((_controller.page ?? _index.toDouble()) - index)
                                .abs();
                      }
                      final clamped = delta.clamp(0.0, 1.0);
                      return Opacity(
                        opacity: (1 - clamped * 0.55).clamp(0.35, 1.0),
                        child: Transform.scale(
                          scale: 1 - clamped * 0.12,
                          child: child,
                        ),
                      );
                    },
                    child: current.media.isImage
                        ? Center(
                            child: Image.network(
                              current.media.signedUrl,
                              fit: BoxFit.contain,
                            ),
                          )
                        : Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.videocam_outlined,
                                  size: 64,
                                  color: Colors.white54,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  current.media.fileName,
                                  style: const TextStyle(color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                  );
                },
              ),
            ),
            if (item.caption != null)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: Text(
                  item.caption!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'Précédent',
                    onPressed: _index == 0 ? null : () => _goTo(_index - 1),
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: _playing ? 'Pause' : 'Diaporama',
                    onPressed: _togglePlay,
                    icon: Icon(
                      _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Suivant',
                    onPressed: _index == widget.items.length - 1
                        ? null
                        : () => _goTo(_index + 1),
                    icon: const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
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
