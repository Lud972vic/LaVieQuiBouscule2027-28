import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'messaging_repository.dart';

final chatMessagesProvider = FutureProvider.autoDispose
    .family<List<ChatMessage>, String>(
  (ref, conversationId) => ref
      .watch(messagingRepositoryProvider)
      .fetchMessages(conversationId),
);

/// Fil de discussion : bulles, réponses, pièces jointes médias.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.title,
  });

  final String conversationId;
  final String title;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  ChatMessage? _replyTo;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    // Marque la conversation comme lue à l'ouverture.
    Future.microtask(() => ref
        .read(messagingRepositoryProvider)
        .markRead(widget.conversationId));
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(
            _scrollController.position.maxScrollExtent);
      }
    });
  }

  Future<void> _send() async {
    final body = _controller.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await ref.read(messagingRepositoryProvider).sendMessage(
            conversationId: widget.conversationId,
            body: body,
            replyToId: _replyTo?.id,
          );
      _controller.clear();
      setState(() => _replyTo = null);
      ref.invalidate(chatMessagesProvider(widget.conversationId));
      _scrollToBottom();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Envoi impossible. Réessayez.')),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _attach() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const [
        'jpg', 'jpeg', 'png', 'gif', 'webp', 'heic',
        'mp4', 'mov', 'webm', 'm4v',
        'mp3', 'm4a', 'ogg', 'wav', 'aac',
        'pdf', 'doc', 'docx', 'txt',
      ],
    );
    final file = files.firstOrNull;
    if (file == null || !mounted) return;

    final bytes = await file.readAsBytes();
    if (!mounted) return;

    final kind = _mediaKind(file.name);
    final mime = _mimeFor(file.name, kind);

    setState(() => _sending = true);
    try {
      await ref.read(messagingRepositoryProvider).sendMedia(
            conversationId: widget.conversationId,
            fileName: file.name,
            bytes: bytes,
            mimeType: mime,
            kind: kind,
          );
      ref.invalidate(chatMessagesProvider(widget.conversationId));
      _scrollToBottom();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Envoi du fichier impossible.')),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  static String _mediaKind(String name) {
    final ext = name.split('.').last.toLowerCase();
    if (const ['jpg', 'jpeg', 'png', 'gif', 'webp', 'heic'].contains(ext)) {
      return 'image';
    }
    if (const ['mp4', 'mov', 'webm', 'm4v'].contains(ext)) return 'video';
    if (const ['mp3', 'm4a', 'ogg', 'wav', 'aac'].contains(ext)) return 'audio';
    return 'file';
  }

  static String _mimeFor(String name, String kind) {
    final ext = name.split('.').last.toLowerCase();
    const map = {
      'jpg': 'image/jpeg', 'jpeg': 'image/jpeg', 'png': 'image/png',
      'gif': 'image/gif', 'webp': 'image/webp', 'heic': 'image/heic',
      'mp4': 'video/mp4', 'mov': 'video/quicktime', 'webm': 'video/webm',
      'm4v': 'video/mp4',
      'mp3': 'audio/mpeg', 'm4a': 'audio/mp4', 'ogg': 'audio/ogg',
      'wav': 'audio/wav', 'aac': 'audio/aac',
      'pdf': 'application/pdf', 'txt': 'text/plain',
    };
    return map[ext] ??
        (kind == 'image'
            ? 'image/jpeg'
            : kind == 'video'
                ? 'video/mp4'
                : kind == 'audio'
                    ? 'audio/mpeg'
                    : 'application/octet-stream');
  }

  void _onLongPress(ChatMessage message) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.reply),
              title: const Text('Répondre'),
              onTap: () {
                setState(() => _replyTo = message);
                Navigator.pop(context);
              },
            ),
            if (message.isMine)
              ListTile(
                leading: const Icon(Icons.delete_outline,
                    color: Colors.red),
                title: const Text('Supprimer',
                    style: TextStyle(color: Colors.red)),
                onTap: () async {
                  Navigator.pop(context);
                  try {
                    await ref
                        .read(messagingRepositoryProvider)
                        .deleteMessage(message.id);
                    ref.invalidate(
                        chatMessagesProvider(widget.conversationId));
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Suppression impossible.')),
                      );
                    }
                  }
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(chatMessagesProvider(widget.conversationId));

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Expanded(
            child: messages.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text('Erreur : $error')),
              data: (list) {
                if (list.isEmpty) {
                  return Center(
                    child: Text(
                      'Soyez le premier à écrire.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  );
                }
                _scrollToBottom();
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 16),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final message = list[index];
                    return _Bubble(
                      message: message,
                      onLongPress: () => _onLongPress(message),
                    );
                  },
                );
              },
            ),
          ),
          if (_replyTo != null)
            Material(
              color: const Color(0xFFF1ECE2),
              child: ListTile(
                dense: true,
                leading: const Icon(Icons.reply, size: 18),
                title: Text(
                  'En réponse à ${_replyTo!.authorName}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  _replyTo!.body ??
                      (_replyTo!.media != null ? 'Média' : ''),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => setState(() => _replyTo = null),
                ),
              ),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    tooltip: 'Joindre un fichier',
                    icon: const Icon(Icons.attach_file),
                    color: const Color(0xFF263F39),
                    onPressed: _sending ? null : _attach,
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 5,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Votre message…',
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFFFFDF9),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Envoyer',
                    icon: _sending
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.send),
                    onPressed: _sending ? null : _send,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.onLongPress});

  final ChatMessage message;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final isMine = message.isMine;
    final time =
        '${message.createdAt.toLocal().hour.toString().padLeft(2, '0')}:'
        '${message.createdAt.toLocal().minute.toString().padLeft(2, '0')}';

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: onLongPress,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78,
          ),
          decoration: BoxDecoration(
            color: isMine
                ? const Color(0xFF263F39)
                : const Color(0xFFFFFDF9),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(isMine ? 16 : 4),
              bottomRight: Radius.circular(isMine ? 4 : 16),
            ),
            border: isMine
                ? null
                : Border.all(color: const Color(0xFFE7DED1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isMine)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    message.authorName,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF8B422A),
                    ),
                  ),
                ),
              if (message.replyToBody != null ||
                  message.replyToAuthor != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isMine
                        ? Colors.white.withValues(alpha: 0.12)
                        : const Color(0xFFF1ECE2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '↩ ${message.replyToAuthor ?? ''} : '
                    '${message.replyToBody ?? ''}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: isMine
                          ? Colors.white.withValues(alpha: 0.85)
                          : const Color(0xFF55605B),
                    ),
                  ),
                ),
              if (message.media != null) _MediaContent(media: message.media!),
              if (message.body != null && message.body!.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(
                      top: message.media != null ? 6 : 0),
                  child: Text(
                    message.body!,
                    style: TextStyle(
                      color: isMine ? Colors.white : const Color(0xFF252B29),
                      fontSize: 15,
                      height: 1.4,
                    ),
                  ),
                ),
              const SizedBox(height: 2),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  time,
                  style: TextStyle(
                    fontSize: 10,
                    color: isMine
                        ? Colors.white.withValues(alpha: 0.6)
                        : const Color(0xFF55605B),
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

class _MediaContent extends StatelessWidget {
  const _MediaContent({required this.media});

  final MessageMedia media;

  @override
  Widget build(BuildContext context) {
    if (media.kind == 'image') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          media.signedUrl,
          width: 220,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _fileTile(context),
        ),
      );
    }
    return _fileTile(context);
  }

  Widget _fileTile(BuildContext context) {
    final icon = switch (media.kind) {
      'video' => Icons.videocam_outlined,
      'audio' => Icons.audio_file_outlined,
      _ => Icons.insert_drive_file_outlined,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF1ECE2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: const Color(0xFF263F39)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              media.fileName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
