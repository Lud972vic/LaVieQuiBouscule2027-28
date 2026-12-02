import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';
import 'package:video_player/video_player.dart';

import 'messaging_repository.dart';

final chatMessagesProvider = FutureProvider.autoDispose
    .family<List<ChatMessage>, String>(
      (ref, conversationId) =>
          ref.watch(messagingRepositoryProvider).fetchMessages(conversationId),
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
  final _recorder = AudioRecorder();
  ChatMessage? _replyTo;
  bool _sending = false;

  // Recherche dans le fil
  bool _searching = false;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  // Enregistrement vocal en cours
  bool _recording = false;
  Timer? _recordTimer;
  int _recordSeconds = 0;
  AudioEncoder _activeEncoder = AudioEncoder.opus;
  String _recordMimeType = 'audio/webm';
  String _recordExt = 'webm';

  /// Codec à utiliser selon ce que le navigateur sait encoder
  /// (Chrome/Firefox : opus/webm ; Safari : mp4/aac ou wav).
  static const _encoderCandidates = [
    (AudioEncoder.opus, 'audio/webm', 'webm'),
    (AudioEncoder.aacLc, 'audio/mp4', 'm4a'),
    (AudioEncoder.wav, 'audio/wav', 'wav'),
  ];

  @override
  void initState() {
    super.initState();
    // Marque la conversation comme lue à l'ouverture.
    Future.microtask(
      () =>
          ref.read(messagingRepositoryProvider).markRead(widget.conversationId),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    _recordTimer?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  Future<void> _send() async {
    final body = _controller.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await ref
          .read(messagingRepositoryProvider)
          .sendMessage(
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
        'jpg',
        'jpeg',
        'png',
        'gif',
        'webp',
        'heic',
        'mp4',
        'mov',
        'webm',
        'm4v',
        'mp3',
        'm4a',
        'ogg',
        'wav',
        'aac',
        'pdf',
        'doc',
        'docx',
        'txt',
      ],
    );
    final file = files.firstOrNull;
    if (file == null || !mounted) return;

    final bytes = await file.readAsBytes();
    if (!mounted) return;

    final kind = _mediaKind(file.name);
    final mime = _mimeFor(file.name, kind);

    // Légende optionnelle avant envoi.
    final caption = await _askCaption(file.name, kind, bytes);
    if (caption == null || !mounted) return;

    setState(() => _sending = true);
    try {
      await ref
          .read(messagingRepositoryProvider)
          .sendMedia(
            conversationId: widget.conversationId,
            fileName: file.name,
            bytes: bytes,
            mimeType: mime,
            kind: kind,
            caption: caption.isEmpty ? null : caption,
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

  /// Demande une légende optionnelle avant l'envoi d'un média.
  /// Retourne null si l'utilisateur annule.
  Future<String?> _askCaption(
    String fileName,
    String kind,
    Uint8List bytes,
  ) async {
    final controller = TextEditingController();
    final icon = switch (kind) {
      'image' => Icons.image_outlined,
      'video' => Icons.videocam_outlined,
      'audio' => Icons.audio_file_outlined,
      _ => Icons.insert_drive_file_outlined,
    };

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Joindre un fichier'),
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (kind == 'image')
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.memory(
                    bytes,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        const Icon(Icons.broken_image_outlined, size: 48),
                  ),
                )
              else
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(icon, size: 32, color: const Color(0xFF263F39)),
                  title: Text(
                    fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                autofocus: true,
                maxLines: 3,
                minLines: 1,
                decoration: const InputDecoration(
                  labelText: 'Légende (optionnel)',
                  hintText: 'Un petit mot pour vos proches…',
                ),
                onSubmitted: (_) =>
                    Navigator.pop(context, controller.text.trim()),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Envoyer'),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  // ---------- Message vocal ----------

  Future<void> _toggleRecording() async {
    if (_recording) {
      await _stopAndSendRecording();
      return;
    }
    try {
      final permitted = await _recorder.hasPermission();
      if (!permitted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Accès au micro refusé.')),
          );
        }
        return;
      }
      // Choix du codec supporté par le navigateur.
      (AudioEncoder, String, String)? chosen;
      for (final candidate in _encoderCandidates) {
        if (await _recorder.isEncoderSupported(candidate.$1)) {
          chosen = candidate;
          break;
        }
      }
      if (chosen == null) {
        throw Exception('Aucun codec audio supporté par ce navigateur');
      }
      _activeEncoder = chosen.$1;
      _recordMimeType = chosen.$2;
      _recordExt = chosen.$3;

      // Sur le web, startStream n'accepte que pcm16bits : on utilise
      // start()/stop() qui renvoie une blob URL à la fin de la prise.
      // (path ignoré sur web ; conservé pour les plateformes natives.)
      await _recorder.start(
        RecordConfig(
          encoder: _activeEncoder,
          bitRate: 48000,
          sampleRate: 44100,
        ),
        path: 'voice-message',
      );
      _recordSeconds = 0;
      setState(() => _recording = true);
      _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _recordSeconds++);
      });
    } catch (e) {
      debugPrint('Enregistrement vocal impossible : $e');
      final detail = e is PlatformException ? (e.message ?? '$e') : '$e';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Enregistrement impossible : $detail')),
        );
      }
    }
  }

  Future<void> _cancelRecording() async {
    _recordTimer?.cancel();
    await _recorder.stop();
    if (mounted) setState(() => _recording = false);
  }

  Future<void> _stopAndSendRecording() async {
    _recordTimer?.cancel();
    final url = await _recorder.stop();
    if (mounted) setState(() => _recording = false);

    if (url == null || url.isEmpty) return;

    // Récupération des octets depuis la blob URL.
    final Uint8List bytes;
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }
      bytes = response.bodyBytes;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Audio illisible.')));
      }
      return;
    }
    if (bytes.isEmpty) return;

    // Légende optionnelle, comme pour les fichiers joints.
    final caption = await _askCaption('Message vocal', 'audio', bytes);
    if (caption == null || !mounted) return;

    final name = 'vocal-${DateTime.now().millisecondsSinceEpoch}.$_recordExt';
    setState(() => _sending = true);
    try {
      await ref
          .read(messagingRepositoryProvider)
          .sendMedia(
            conversationId: widget.conversationId,
            fileName: name,
            bytes: bytes,
            mimeType: _recordMimeType,
            kind: 'audio',
            caption: caption.isEmpty ? null : caption,
          );
      ref.invalidate(chatMessagesProvider(widget.conversationId));
      _scrollToBottom();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Envoi du vocal impossible.')),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  // ---------- Téléchargement / zoom des médias ----------

  Future<void> _downloadMedia(MessageMedia media, BuildContext context) async {
    try {
      final response = await http.get(Uri.parse(media.signedUrl));
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }
      final ext = media.fileName.contains('.')
          ? media.fileName.split('.').last
          : '';
      await FileSaver.instance.saveFile(
        name: media.fileName,
        bytes: response.bodyBytes,
        fileExtension: ext,
        mimeType: MimeType.custom,
        customMimeType: media.mimeType,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('« ${media.fileName} » téléchargé.')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Téléchargement impossible.')),
        );
      }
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
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
      'gif': 'image/gif',
      'webp': 'image/webp',
      'heic': 'image/heic',
      'mp4': 'video/mp4',
      'mov': 'video/quicktime',
      'webm': 'video/webm',
      'm4v': 'video/mp4',
      'mp3': 'audio/mpeg',
      'm4a': 'audio/mp4',
      'ogg': 'audio/ogg',
      'wav': 'audio/wav',
      'aac': 'audio/aac',
      'pdf': 'application/pdf',
      'txt': 'text/plain',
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

  Widget _buildComposer() {
    return Row(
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
                horizontal: 16,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              filled: true,
              fillColor: const Color(0xFFFFFDF9),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          tooltip: 'Message vocal',
          icon: const Icon(Icons.mic_none),
          color: const Color(0xFF8B422A),
          onPressed: _sending ? null : _toggleRecording,
        ),
        const SizedBox(width: 4),
        IconButton.filled(
          tooltip: 'Envoyer',
          icon: _sending
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.send),
          onPressed: _sending ? null : _send,
        ),
      ],
    );
  }

  Widget _buildRecordingBar() {
    final mm = (_recordSeconds ~/ 60).toString().padLeft(2, '0');
    final ss = (_recordSeconds % 60).toString().padLeft(2, '0');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6EF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFC47D62)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Annuler',
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: _cancelRecording,
          ),
          const Icon(Icons.fiber_manual_record, color: Colors.red, size: 14),
          const SizedBox(width: 8),
          Text(
            'Enregistrement $mm:$ss',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF8B422A),
            ),
          ),
          const Spacer(),
          IconButton.filled(
            tooltip: 'Envoyer le vocal',
            icon: const Icon(Icons.send),
            onPressed: _stopAndSendRecording,
          ),
        ],
      ),
    );
  }

  /// Ajoute ou retire une de mes réactions sur un message.
  Future<void> _toggleReaction(ChatMessage message, String emoji) async {
    try {
      await ref
          .read(messagingRepositoryProvider)
          .toggleReaction(message.id, emoji);
      ref.invalidate(chatMessagesProvider(widget.conversationId));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Réaction impossible.')));
      }
    }
  }

  /// Édition du corps d'un message (texte ou légende de média).
  Future<void> _editMessage(ChatMessage message) async {
    final controller = TextEditingController(text: message.body ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier le message'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 4,
          minLines: 1,
          maxLength: 4000,
          decoration: const InputDecoration(
            hintText: 'Votre message…',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (v) => Navigator.pop(context, v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (result == null || result.isEmpty || !mounted) return;
    if (result == (message.body ?? '')) return;

    try {
      await ref
          .read(messagingRepositoryProvider)
          .editMessage(message.id, result);
      ref.invalidate(chatMessagesProvider(widget.conversationId));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Modification impossible.')),
        );
      }
    }
  }

  void _onLongPress(ChatMessage message) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Réactions rapides
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final emoji in const [
                    '❤️',
                    '😂',
                    '👍',
                    '😮',
                    '😢',
                    '🙏',
                  ])
                    IconButton(
                      tooltip: 'Réagir $emoji',
                      onPressed: () {
                        Navigator.pop(context);
                        _toggleReaction(message, emoji);
                      },
                      icon: Text(emoji, style: const TextStyle(fontSize: 24)),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.reply),
              title: const Text('Répondre'),
              onTap: () {
                setState(() => _replyTo = message);
                Navigator.pop(context);
              },
            ),
            if (message.isMine) ...[
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Modifier'),
                onTap: () {
                  Navigator.pop(context);
                  _editMessage(message);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text(
                  'Supprimer',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  try {
                    await ref
                        .read(messagingRepositoryProvider)
                        .deleteMessage(message);
                    ref.invalidate(chatMessagesProvider(widget.conversationId));
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Suppression impossible.'),
                        ),
                      );
                    }
                  }
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(chatMessagesProvider(widget.conversationId));

    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Rechercher dans la discussion…',
                  border: InputBorder.none,
                  filled: false,
                ),
                style: const TextStyle(fontSize: 16),
                onChanged: (v) =>
                    setState(() => _searchQuery = v.trim().toLowerCase()),
              )
            : Text(widget.title),
        actions: [
          IconButton(
            tooltip: _searching ? 'Fermer la recherche' : 'Rechercher',
            icon: Icon(_searching ? Icons.close : Icons.search),
            onPressed: () => setState(() {
              _searching = !_searching;
              if (!_searching) {
                _searchController.clear();
                _searchQuery = '';
              }
            }),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text('Erreur : $error')),
              data: (list) {
                final visible = _searchQuery.isEmpty
                    ? list
                    : list
                          .where(
                            (m) =>
                                (m.body ?? '').toLowerCase().contains(
                                  _searchQuery,
                                ) ||
                                (m.media?.fileName ?? '')
                                    .toLowerCase()
                                    .contains(_searchQuery),
                          )
                          .toList();
                if (visible.isEmpty) {
                  return Center(
                    child: Text(
                      _searchQuery.isEmpty
                          ? 'Soyez le premier à écrire.'
                          : 'Aucun message ne correspond.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  );
                }
                _scrollToBottom();
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 16,
                  ),
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final message = visible[index];
                    return _Bubble(
                      message: message,
                      onLongPress: () => _onLongPress(message),
                      onMediaDownload: (media) =>
                          _downloadMedia(media, context),
                      onReact: (emoji) => _toggleReaction(message, emoji),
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
                  _replyTo!.body ?? (_replyTo!.media != null ? 'Média' : ''),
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
              child: _recording ? _buildRecordingBar() : _buildComposer(),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.message,
    required this.onLongPress,
    required this.onMediaDownload,
    required this.onReact,
  });

  final ChatMessage message;
  final VoidCallback onLongPress;
  final void Function(MessageMedia media) onMediaDownload;
  final void Function(String emoji) onReact;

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
            color: isMine ? const Color(0xFF263F39) : const Color(0xFFFFFDF9),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(isMine ? 16 : 4),
              bottomRight: Radius.circular(isMine ? 4 : 16),
            ),
            border: isMine ? null : Border.all(color: const Color(0xFFE7DED1)),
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
              if (message.replyToBody != null || message.replyToAuthor != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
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
              if (message.media != null)
                _MediaContent(
                  media: message.media!,
                  onDownload: () => onMediaDownload(message.media!),
                ),
              if (message.body != null && message.body!.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: message.media != null ? 6 : 0),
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
                  '${message.editedAt != null ? 'modifié · ' : ''}$time',
                  style: TextStyle(
                    fontSize: 10,
                    color: isMine
                        ? Colors.white.withValues(alpha: 0.6)
                        : const Color(0xFF55605B),
                  ),
                ),
              ),
              if (message.reactions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      for (final r in message.reactions)
                        GestureDetector(
                          onTap: () => onReact(r.emoji),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: r.mine
                                  ? (isMine
                                        ? Colors.white.withValues(alpha: 0.25)
                                        : const Color(0xFFE3B7A4))
                                  : (isMine
                                        ? Colors.white.withValues(alpha: 0.12)
                                        : const Color(0xFFF1ECE2)),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: r.mine
                                    ? const Color(0xFFC47D62)
                                    : Colors.transparent,
                              ),
                            ),
                            child: Text(
                              '${r.emoji} ${r.count > 1 ? r.count : ''}',
                              style: const TextStyle(fontSize: 12),
                            ),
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

class _MediaContent extends StatelessWidget {
  const _MediaContent({required this.media, required this.onDownload});

  final MessageMedia media;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    return switch (media.kind) {
      'image' => _image(context),
      'audio' => _AudioPlayerTile(media: media, onDownload: onDownload),
      'video' => _VideoPlayerTile(media: media, onDownload: onDownload),
      _ => _fileTile(context),
    };
  }

  Widget _image(BuildContext context) {
    return GestureDetector(
      onTap: () => _openZoom(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          media.signedUrl,
          width: 220,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _fileTile(context),
        ),
      ),
    );
  }

  void _openZoom(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            InteractiveViewer(
              maxScale: 6,
              child: Center(child: Image.network(media.signedUrl)),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: Row(
                children: [
                  IconButton.filledTonal(
                    tooltip: 'Télécharger',
                    icon: const Icon(Icons.download),
                    onPressed: () {
                      onDownload();
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: 'Fermer',
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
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
          IconButton(
            tooltip: 'Télécharger',
            icon: const Icon(Icons.download, size: 18),
            color: const Color(0xFF263F39),
            visualDensity: VisualDensity.compact,
            onPressed: onDownload,
          ),
        ],
      ),
    );
  }
}

/// Lecteur audio compact pour les messages vocaux et fichiers audio.
class _AudioPlayerTile extends StatefulWidget {
  const _AudioPlayerTile({required this.media, required this.onDownload});

  final MessageMedia media;
  final VoidCallback onDownload;

  @override
  State<_AudioPlayerTile> createState() => _AudioPlayerTileState();
}

class _AudioPlayerTileState extends State<_AudioPlayerTile> {
  final _player = AudioPlayer();
  bool _playing = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  StreamSubscription? _posSub;
  StreamSubscription? _durSub;
  StreamSubscription? _stateSub;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _posSub = _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _durSub = _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
    _stateSub = _player.onPlayerStateChanged.listen((s) {
      if (mounted) setState(() => _playing = s == PlayerState.playing);
    });
    _player.setSourceUrl(widget.media.signedUrl).catchError((_) {
      if (mounted) setState(() => _failed = true);
    });
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _durSub?.cancel();
    _stateSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_playing) {
      await _player.pause();
    } else {
      await _player.resume();
    }
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      // Repli : tuile fichier + téléchargement.
      return _fallbackTile(context);
    }
    final progress = _duration.inMilliseconds > 0
        ? _position.inMilliseconds / _duration.inMilliseconds
        : 0.0;
    return Container(
      width: 230,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF1ECE2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton.filledTonal(
                tooltip: _playing ? 'Pause' : 'Écouter',
                iconSize: 20,
                style: IconButton.styleFrom(
                  minimumSize: const Size(36, 36),
                  backgroundColor: const Color(0xFF263F39),
                  foregroundColor: Colors.white,
                ),
                icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
                onPressed: _toggle,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.media.fileName.startsWith('vocal-')
                          ? 'Message vocal'
                          : widget.media.fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                    Text(
                      '${_fmt(_position)} / ${_fmt(_duration)}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF55605B),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Télécharger',
                icon: const Icon(Icons.download, size: 18),
                color: const Color(0xFF263F39),
                visualDensity: VisualDensity.compact,
                onPressed: widget.onDownload,
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 4,
              backgroundColor: const Color(0xFFE7DED1),
              valueColor: const AlwaysStoppedAnimation(Color(0xFF263F39)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallbackTile(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF1ECE2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.audio_file_outlined,
            size: 20,
            color: Color(0xFF263F39),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              widget.media.fileName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13),
            ),
          ),
          IconButton(
            tooltip: 'Télécharger',
            icon: const Icon(Icons.download, size: 18),
            color: const Color(0xFF263F39),
            visualDensity: VisualDensity.compact,
            onPressed: widget.onDownload,
          ),
        ],
      ),
    );
  }
}

/// Lecteur vidéo intégré pour les messages vidéo.
class _VideoPlayerTile extends StatefulWidget {
  const _VideoPlayerTile({required this.media, required this.onDownload});

  final MessageMedia media;
  final VoidCallback onDownload;

  @override
  State<_VideoPlayerTile> createState() => _VideoPlayerTileState();
}

class _VideoPlayerTileState extends State<_VideoPlayerTile> {
  VideoPlayerController? _controller;
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.media.signedUrl),
      );
      await controller.initialize();
      controller.setLooping(false);
      if (mounted) {
        setState(() {
          _controller = controller;
          _ready = true;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _toggle() {
    final controller = _controller;
    if (controller == null) return;
    setState(() {
      controller.value.isPlaying ? controller.pause() : controller.play();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (_failed || (_ready && controller == null)) {
      return _fallbackTile(context);
    }
    if (!_ready || controller == null) {
      return Container(
        width: 220,
        height: 140,
        decoration: BoxDecoration(
          color: const Color(0xFFF1ECE2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    return Container(
      width: 240,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(10),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AspectRatio(
            aspectRatio: controller.value.aspectRatio,
            child: VideoPlayer(controller),
          ),
          IconButton.filled(
            iconSize: 32,
            style: IconButton.styleFrom(
              backgroundColor: Colors.black54,
              foregroundColor: Colors.white,
            ),
            icon: Icon(
              controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
            ),
            onPressed: _toggle,
          ),
          Positioned(
            top: 4,
            right: 4,
            child: IconButton(
              tooltip: 'Télécharger',
              icon: const Icon(Icons.download, size: 18, color: Colors.white),
              onPressed: widget.onDownload,
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallbackTile(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF1ECE2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.videocam_outlined,
            size: 20,
            color: Color(0xFF263F39),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              widget.media.fileName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13),
            ),
          ),
          IconButton(
            tooltip: 'Télécharger',
            icon: const Icon(Icons.download, size: 18),
            color: const Color(0xFF263F39),
            visualDensity: VisualDensity.compact,
            onPressed: widget.onDownload,
          ),
        ],
      ),
    );
  }
}
