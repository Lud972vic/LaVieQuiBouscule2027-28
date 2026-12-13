import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/brand.dart';
import '../premium/premium_gate.dart';
import 'memories_repository.dart';

class AlbumCommentsSheet extends ConsumerStatefulWidget {
  const AlbumCommentsSheet({
    super.key,
    required this.albumId,
    required this.circleId,
    required this.title,
  });

  final String albumId;
  final String circleId;
  final String title;

  @override
  ConsumerState<AlbumCommentsSheet> createState() =>
      _AlbumCommentsSheetState();
}

class _AlbumCommentsSheetState extends ConsumerState<AlbumCommentsSheet> {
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
      await ref.read(memoriesRepositoryProvider).addAlbumComment(
            albumId: widget.albumId,
            body: body,
          );
      _controller.clear();
      ref.invalidate(albumCommentsProvider(widget.albumId));
      ref.invalidate(albumsProvider(widget.circleId));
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

  Future<void> _delete(MemoryComment comment) async {
    try {
      await ref.read(memoriesRepositoryProvider).deleteAlbumComment(comment.id);
      ref.invalidate(albumCommentsProvider(widget.albumId));
      ref.invalidate(albumsProvider(widget.circleId));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Suppression impossible.')),
        );
      }
    }
  }

  Future<void> _edit(MemoryComment comment) async {
    var body = comment.body;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Modifier le commentaire'),
        content: TextFormField(
          initialValue: comment.body,
          autofocus: true,
          minLines: 1,
          maxLines: 4,
          decoration: const InputDecoration(labelText: 'Commentaire'),
          onChanged: (value) => body = value,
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
    if (saved != true || body.trim().isEmpty || !mounted) return;
    try {
      await ref.read(memoriesRepositoryProvider).updateAlbumComment(
            commentId: comment.id,
            body: body,
          );
      ref.invalidate(albumCommentsProvider(widget.albumId));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Modification impossible.')),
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
    final comments = ref.watch(albumCommentsProvider(widget.albumId));
    final colors = Theme.of(context).colorScheme;
    final height = MediaQuery.sizeOf(context).height * 0.72;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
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
                      'Commentaires · ${widget.title}',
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
                loading: () => const Center(child: CircularProgressIndicator()),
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
                          AppLocalizations.of(context)!.albumsBeFirst,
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
                                    if (comment.isMine) ...[
                                      IconButton(
                                        tooltip: 'Modifier le commentaire',
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () => _edit(comment),
                                        icon: Icon(
                                          Icons.edit_outlined,
                                          size: 17,
                                          color: colors.primary,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Supprimer le commentaire',
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () => _delete(comment),
                                        icon: Icon(
                                          Icons.delete_outline_rounded,
                                          size: 17,
                                          color: colors.error,
                                        ),
                                      ),
                                    ],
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
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(context)!.albumsCommentHint,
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

