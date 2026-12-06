/// Détail d'un album : grille de médias, ajout de photos/vidéos, export ZIP.
///
/// Route : `/circles/:circleId/albums/:albumId?title=...`.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  void _preview(AlbumItem item) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        insetPadding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620, maxHeight: 620),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 6, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.media.fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Retirer de l’album',
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        _remove(item);
                      },
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Fermer',
                      onPressed: () => Navigator.pop(dialogContext),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              if (item.media.isImage)
                Flexible(
                  child: InteractiveViewer(
                    maxScale: 6,
                    child: Image.network(
                      item.media.signedUrl,
                      fit: BoxFit.contain,
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.videocam_outlined, size: 56),
                      const SizedBox(height: 10),
                      Text(item.media.fileName),
                    ],
                  ),
                ),
              if (item.caption != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: Text(item.caption!),
                ),
            ],
          ),
        ),
      ),
    );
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
        title: Text(widget.title),
        actions: [
          IconButton(
            tooltip: 'Exporter l’album en ZIP',
            onPressed: _busy || (items.value?.isEmpty ?? true)
                ? null
                : () => _export(items.value!),
            icon: const Icon(Icons.archive_outlined),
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
                      onTap: () => _preview(item),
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
