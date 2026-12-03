import 'dart:async';
import 'dart:math' as math;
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

import '../../theme/app_theme.dart';
import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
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
  bool _didInitialScroll = false;
  bool _showJumpButton = false;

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
    _scrollController.addListener(_onScroll);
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
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _recordTimer?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final atBottom = position.maxScrollExtent - position.pixels <= 160;
    if (atBottom == !_showJumpButton) return;
    setState(() => _showJumpButton = !atBottom);
  }

  void _scrollToBottom({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final target = _scrollController.position.maxScrollExtent;
      if (animate && !appReducesMotion(context)) {
        _scrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
        );
      } else {
        _scrollController.jumpTo(target);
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
    final colors = Theme.of(context).colorScheme;
    return Container(
      key: const ValueKey('composer'),
      padding: const EdgeInsets.fromLTRB(8, 7, 7, 7),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.65),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _ComposerIconButton(
            icon: Icons.attach_file_rounded,
            tooltip: 'Joindre un fichier',
            onPressed: _sending ? null : _attach,
          ),
          const SizedBox(width: 2),
          Expanded(
            child: TextField(
              controller: _controller,
              minLines: 1,
              maxLines: 5,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              style: Theme.of(context).textTheme.bodyMedium,
              decoration: InputDecoration(
                hintText: 'Votre message…',
                filled: false,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 12,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(width: 2),
          _ComposerIconButton(
            icon: Icons.mic_none_rounded,
            tooltip: 'Message vocal',
            onPressed: _sending ? null : _toggleRecording,
          ),
          const SizedBox(width: 4),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, _) {
              final hasText = value.text.trim().isNotEmpty;
              return AnimatedScale(
                scale: hasText ? 1 : 0.94,
                duration: appMotion(
                  context,
                  const Duration(milliseconds: 160),
                ),
                child: IconButton(
                  tooltip: 'Envoyer',
                  onPressed: _sending ? null : _send,
                  style: IconButton.styleFrom(
                    backgroundColor: hasText
                        ? colors.primary
                        : colors.surfaceContainerHigh,
                    foregroundColor: hasText
                        ? colors.onPrimary
                        : colors.onSurfaceVariant,
                    minimumSize: const Size(46, 46),
                  ),
                  icon: _sending
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded, size: 21),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRecordingBar() {
    final colors = Theme.of(context).colorScheme;
    final mm = (_recordSeconds ~/ 60).toString().padLeft(2, '0');
    final ss = (_recordSeconds % 60).toString().padLeft(2, '0');

    return Container(
      key: const ValueKey('recording'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colors.secondaryContainer,
            colors.secondary.withValues(alpha: 0.28),
          ],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: colors.secondary.withValues(alpha: 0.55)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Annuler l’enregistrement',
            icon: Icon(Icons.delete_outline_rounded, color: colors.error),
            onPressed: _cancelRecording,
          ),
          const PulseDot(size: 9, color: AppColors.terracottaInk),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Enregistrement en cours',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: colors.onSecondaryContainer,
                  ),
                ),
                Text(
                  'Appuyez sur envoyer pour partager.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSecondaryContainer.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLowest.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$mm:$ss',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: colors.onSecondaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 6),
          IconButton.filled(
            tooltip: 'Envoyer le vocal',
            icon: const Icon(Icons.send_rounded),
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
      showDragHandle: true,
      builder: (sheetContext) {
        final colors = Theme.of(sheetContext).colorScheme;
        final preview = message.body?.trim().isNotEmpty == true
            ? message.body!
            : (message.media != null ? 'Média joint' : 'Message');

        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    preview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(sheetContext).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Réagir',
                  style: Theme.of(sheetContext).textTheme.labelMedium
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final emoji in const [
                      '❤️',
                      '😂',
                      '👍',
                      '😮',
                      '😢',
                      '🙏',
                    ])
                      InkWell(
                        borderRadius: BorderRadius.circular(15),
                        onTap: () {
                          Navigator.pop(sheetContext);
                          _toggleReaction(message, emoji);
                        },
                        child: Container(
                          width: 46,
                          height: 46,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Text(
                            emoji,
                            style: const TextStyle(fontSize: 23),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Divider(color: colors.outlineVariant),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  leading: const Icon(Icons.reply_rounded),
                  title: const Text('Répondre'),
                  onTap: () {
                    setState(() => _replyTo = message);
                    Navigator.pop(sheetContext);
                  },
                ),
                if (message.isMine) ...[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    leading: const Icon(Icons.edit_outlined),
                    title: const Text('Modifier'),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _editMessage(message);
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    leading: Icon(
                      Icons.delete_outline_rounded,
                      color: colors.error,
                    ),
                    title: Text(
                      'Supprimer',
                      style: TextStyle(color: colors.error),
                    ),
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      try {
                        await ref
                            .read(messagingRepositoryProvider)
                            .deleteMessage(message);
                        ref.invalidate(
                          chatMessagesProvider(widget.conversationId),
                        );
                      } catch (_) {
                        if (mounted) {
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
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(chatMessagesProvider(widget.conversationId));
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        leadingWidth: 60,
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(),
        ),
        titleSpacing: 6,
        title: _searching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Rechercher dans la discussion…',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  isDense: true,
                ),
                style: Theme.of(context).textTheme.bodyLarge,
                onChanged: (v) =>
                    setState(() => _searchQuery = v.trim().toLowerCase()),
              )
            : Row(
                children: [
                  InitialsAvatar(
                    name: widget.title,
                    size: 38,
                    seed: widget.title.length,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontSize: 17),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          'Discussion familiale',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
        actions: [
          IconButton(
            tooltip: _searching ? 'Fermer la recherche' : 'Rechercher',
            icon: Icon(
              _searching ? Icons.close_rounded : Icons.search_rounded,
            ),
            onPressed: () => setState(() {
              _searching = !_searching;
              if (!_searching) {
                _searchController.clear();
                _searchQuery = '';
              }
            }),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: AppBackground(
        showGlow: false,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: messages.when(
                  loading: () => const _ChatSkeleton(),
                  error: (error, _) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: ErrorState(
                        message:
                            'Impossible de charger les messages pour le moment.',
                        onRetry: () => ref.invalidate(
                          chatMessagesProvider(widget.conversationId),
                        ),
                      ),
                    ),
                  ),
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

                    if (!_didInitialScroll && _searchQuery.isEmpty) {
                      _didInitialScroll = true;
                      _scrollToBottom(animate: false);
                    }

                    if (visible.isEmpty) {
                      return Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 380),
                            child: EmptyState(
                              icon: _searchQuery.isEmpty
                                  ? Icons.forum_outlined
                                  : Icons.search_off_rounded,
                              title: _searchQuery.isEmpty
                                  ? 'La conversation commence ici'
                                  : 'Aucun message trouvé',
                              message: _searchQuery.isEmpty
                                  ? 'Écrivez le premier message, envoyez une '
                                        'photo ou un vocal. Vos proches seront '
                                        'prévenus.'
                                  : 'Essayez un autre mot ou une autre '
                                        'expression.',
                            ),
                          ),
                        ),
                      );
                    }

                    return Stack(
                      children: [
                        ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.fromLTRB(14, 14, 14, 22),
                          itemCount: visible.length,
                          itemBuilder: (context, index) {
                            final message = visible[index];
                            final showDate =
                                index == 0 ||
                                !_sameDay(
                                  visible[index - 1].createdAt,
                                  message.createdAt,
                                );
                            return Column(
                              children: [
                                if (showDate)
                                  _DateDivider(date: message.createdAt),
                                FadeSlideIn(
                                  key: ValueKey('message-${message.id}'),
                                  duration: const Duration(milliseconds: 340),
                                  offset: const Offset(0, 0.03),
                                  child: _Bubble(
                                    message: message,
                                    onLongPress: () => _onLongPress(message),
                                    onMediaDownload: (media) =>
                                        _downloadMedia(media, context),
                                    onReact: (emoji) =>
                                        _toggleReaction(message, emoji),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        Positioned(
                          right: 14,
                          bottom: 12,
                          child: AnimatedScale(
                            scale: _showJumpButton ? 1 : 0.85,
                            duration: appMotion(
                              context,
                              const Duration(milliseconds: 180),
                            ),
                            child: AnimatedOpacity(
                              opacity: _showJumpButton ? 1 : 0,
                              duration: appMotion(
                                context,
                                const Duration(milliseconds: 180),
                              ),
                              child: _JumpToLatest(
                                onTap: () => _scrollToBottom(),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              AnimatedSwitcher(
                duration: appMotion(context, const Duration(milliseconds: 220)),
                child: _replyTo == null
                    ? const SizedBox(key: ValueKey('no-reply'))
                    : _ReplyPreview(
                        key: ValueKey('reply-${_replyTo!.id}'),
                        message: _replyTo!,
                        onClose: () => setState(() => _replyTo = null),
                      ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                  child: AnimatedSwitcher(
                    duration: appMotion(
                      context,
                      const Duration(milliseconds: 220),
                    ),
                    child: _recording
                        ? _buildRecordingBar()
                        : _buildComposer(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static bool _sameDay(DateTime a, DateTime b) {
    final localA = a.toLocal();
    final localB = b.toLocal();
    return localA.year == localB.year &&
        localA.month == localB.month &&
        localA.day == localB.day;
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
    final colors = Theme.of(context).colorScheme;
    final time =
        '${message.createdAt.toLocal().hour.toString().padLeft(2, '0')}:'
        '${message.createdAt.toLocal().minute.toString().padLeft(2, '0')}';
    final textColor = isMine ? AppColors.ivoryStrong : colors.onSurface;
    final secondaryText = isMine
        ? Colors.white.withValues(alpha: 0.62)
        : colors.onSurfaceVariant;

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Semantics(
        label: 'Message de ${message.authorName}',
        child: GestureDetector(
          onLongPress: onLongPress,
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.fromLTRB(14, 10, 12, 8),
            constraints: BoxConstraints(
              maxWidth: math.min(
                MediaQuery.sizeOf(context).width * 0.78,
                560,
              ),
            ),
            decoration: BoxDecoration(
              gradient: isMine
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.green, AppColors.greenDeep],
                    )
                  : null,
              color: isMine ? null : colors.surfaceContainerLowest,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(20),
                topRight: const Radius.circular(20),
                bottomLeft: Radius.circular(isMine ? 20 : 6),
                bottomRight: Radius.circular(isMine ? 6 : 20),
              ),
              border: isMine
                  ? null
                  : Border.all(
                      color: colors.outlineVariant.withValues(alpha: 0.55),
                    ),
              boxShadow: [
                BoxShadow(
                  color: colors.shadow.withValues(
                    alpha: isMine ? 0.12 : 0.05,
                  ),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isMine)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      message.authorName,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                if (message.replyToBody != null ||
                    message.replyToAuthor != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isMine
                          ? Colors.white.withValues(alpha: 0.12)
                          : colors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.reply_rounded,
                          size: 13,
                          color: secondaryText,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            '${message.replyToAuthor ?? ''} : '
                            '${message.replyToBody ?? ''}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              color: secondaryText,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (message.media != null)
                  _MediaContent(
                    media: message.media!,
                    onDownload: () => onMediaDownload(message.media!),
                  ),
                if (message.body != null && message.body!.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(
                      top: message.media != null ? 7 : 0,
                    ),
                    child: Text(
                      message.body!,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 15,
                        height: 1.45,
                      ),
                    ),
                  ),
                const SizedBox(height: 3),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${message.editedAt != null ? 'modifié · ' : ''}$time',
                    style: TextStyle(fontSize: 10, color: secondaryText),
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
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: r.mine
                                    ? (isMine
                                          ? Colors.white.withValues(alpha: 0.25)
                                          : colors.secondaryContainer)
                                    : (isMine
                                          ? Colors.white.withValues(alpha: 0.12)
                                          : colors.surfaceContainerHigh),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: r.mine
                                      ? AppColors.terracotta
                                      : Colors.transparent,
                                ),
                              ),
                              child: Text(
                                '${r.emoji} ${r.count > 1 ? r.count : ''}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isMine
                                      ? AppColors.ivoryStrong
                                      : colors.onSurface,
                                ),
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
      ),
    );
  }
}

class _DateDivider extends StatelessWidget {
  const _DateDivider({required this.date});

  final DateTime date;

  String get _label {
    final local = date.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(local.year, local.month, local.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Aujourd’hui';
    if (diff == 1) return 'Hier';

    const days = [
      'lundi',
      'mardi',
      'mercredi',
      'jeudi',
      'vendredi',
      'samedi',
      'dimanche',
    ];
    const months = [
      'janvier',
      'février',
      'mars',
      'avril',
      'mai',
      'juin',
      'juillet',
      'août',
      'septembre',
      'octobre',
      'novembre',
      'décembre',
    ];
    if (local.year == now.year) {
      return '${days[local.weekday - 1]} ${local.day} '
          '${months[local.month - 1]}';
    }
    return '${local.day} ${months[local.month - 1]} ${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Divider(
              color: colors.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 10),
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHigh.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              _label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Divider(
              color: colors.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
    );
  }
}

class _JumpToLatest extends StatelessWidget {
  const _JumpToLatest({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: 'Aller aux derniers messages',
      onPressed: onTap,
      icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 22),
      style: IconButton.styleFrom(
        backgroundColor: colors.surfaceContainerLowest,
        foregroundColor: colors.onSurface,
        side: BorderSide(
          color: colors.outlineVariant.withValues(alpha: 0.7),
        ),
        elevation: 3,
        shadowColor: colors.shadow.withValues(alpha: 0.2),
        minimumSize: const Size(42, 42),
      ),
    );
  }
}

class _ReplyPreview extends StatelessWidget {
  const _ReplyPreview({
    super.key,
    required this.message,
    required this.onClose,
  });

  final ChatMessage message;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final preview = message.body?.trim().isNotEmpty == true
        ? message.body!
        : (message.media != null ? 'Média joint' : 'Message');

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 0),
      padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        border: Border(
          left: BorderSide(color: colors.secondary, width: 3),
          top: BorderSide(
            color: colors.outlineVariant.withValues(alpha: 0.5),
          ),
          right: BorderSide(
            color: colors.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.reply_rounded, size: 17, color: colors.secondary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'En réponse à ${message.authorName}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  preview,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Annuler la réponse',
            icon: const Icon(Icons.close_rounded, size: 18),
            onPressed: onClose,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class _ComposerIconButton extends StatelessWidget {
  const _ComposerIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 21),
      style: IconButton.styleFrom(
        backgroundColor: colors.surfaceContainerHigh,
        foregroundColor: colors.onSurfaceVariant,
        disabledBackgroundColor: colors.surfaceContainerHigh.withValues(
          alpha: 0.5,
        ),
        disabledForegroundColor: colors.onSurfaceVariant.withValues(
          alpha: 0.4,
        ),
        minimumSize: const Size(42, 42),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}

class _ChatSkeleton extends StatelessWidget {
  const _ChatSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
        children: [
          for (var i = 0; i < 6; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                mainAxisAlignment: i.isEven
                    ? MainAxisAlignment.start
                    : MainAxisAlignment.end,
                children: [
                  if (i.isEven) ...[
                    PulseSkeleton(
                      width: 32,
                      height: 32,
                      borderRadius: 12,
                      color: colors.surfaceContainerHigh,
                    ),
                    const SizedBox(width: 9),
                  ],
                  PulseSkeleton(
                    width: 160.0 + ((i * 37) % 110),
                    height: 58.0 + ((i * 13) % 26),
                    borderRadius: 18,
                    color: colors.surfaceContainerHigh.withValues(alpha: 0.8),
                  ),
                ],
              ),
            ),
        ],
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
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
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
            color: Theme.of(context).colorScheme.primary,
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
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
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
                color: Theme.of(context).colorScheme.primary,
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
              backgroundColor: Theme.of(context).colorScheme.outlineVariant,
              valueColor: AlwaysStoppedAnimation(
                Theme.of(context).colorScheme.primary,
              ),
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
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.audio_file_outlined,
            size: 20,
            color: Theme.of(context).colorScheme.primary,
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
            color: Theme.of(context).colorScheme.primary,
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
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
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
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.videocam_outlined,
            size: 20,
            color: Theme.of(context).colorScheme.primary,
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
            color: Theme.of(context).colorScheme.primary,
            visualDensity: VisualDensity.compact,
            onPressed: widget.onDownload,
          ),
        ],
      ),
    );
  }
}
