/// Écran de discussion (chat) — le plus gros fichier du projet (~3900 lignes).
///
/// Route : `/chat/:conversationId` (plein écran, hors de la coque de
/// navigation — voir app_router.dart).
///
/// Architecture interne :
/// - `_ChatScreenState` : toute la logique (envoi, pièce jointe, vocal,
///   recherche, pagination, réactions, édition, suppression) ;
/// - les widgets `_ChatHeader`, `_Bubble`, `_ComposerIconButton`,
///   `_AudioPlayerTile`, `_VideoPlayerTile`… sont purement visuels ;
/// - les données viennent de [MessagingRepository] (messaging_repository.dart) :
///   ce fichier ne fait AUCUNE requête Supabase directement.
///
/// ⚠️ Points sensibles :
/// - La liste est « inversée » (`reverse: true`) : l'offset 0 = le bas
///   (messages récents), défiler vers le haut charge l'historique
///   (`_loadOlderMessages`, pagination par date `before:`).
/// - L'enregistrement vocal choisit un codec selon le navigateur
///   (`_encoderCandidates`) : ne pas supprimer les fallbacks webm/mp4/wav.
/// - Après chaque envoi on fait `ref.invalidate(chatMessagesProvider)` pour
///   recharger le fil — c'est volontaire (pas de realtime branché ici).
/// - Le scroll vers le bas se fait en `addPostFrameCallback` : animer le
///   scroll pendant le build crasherait.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:convert';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:record/record.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import '../../ui/lively_icon.dart';
import '../documents/document_composer_dialog.dart';
import '../documents/document_preview_dialog.dart';
import '../admin/admin_backoffice_repository.dart';
import '../ai/ai_repository.dart';
import '../ai/tts_button.dart';
import '../premium/premium_gate.dart';
import '../tours/guided_tour.dart';
import 'conversations_screen.dart';
import 'messaging_repository.dart';

final chatMessagesProvider = FutureProvider.autoDispose
    .family<MessagePage, String>(
      (ref, conversationId) =>
          ref.watch(messagingRepositoryProvider).fetchMessages(conversationId),
    );

/// Cercle auquel appartient la conversation (`null` en privé).
///
/// Sert à proposer « Document familial » dans le chat : un document est
/// toujours rattaché à un cercle (D-40).
final conversationCircleIdProvider = FutureProvider.autoDispose
    .family<String?, String>(
      (ref, conversationId) => ref
          .watch(messagingRepositoryProvider)
          .circleIdForConversation(conversationId),
    );

/// Aperçu court d'un message pour les bandeaux de réponse et la feuille
/// d'actions (un message média ou document n'a pas forcément de corps).
String _messagePreview(ChatMessage message) {
  if (message.body?.trim().isNotEmpty == true) return message.body!;
  if (message.document != null) return 'Document joint';
  if (message.media != null) return 'Média joint';
  return 'Message';
}

/// Fil de discussion : bulles, réponses, pièces jointes médias.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.title,
    this.isDirect = false,
  });

  final String conversationId;
  final String title;
  final bool isDirect;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _composerFocus = FocusNode();
  final _recorder = AudioRecorder();
  ChatMessage? _replyTo;
  bool _sending = false;
  bool _showJumpButton = false;

  // Recherche dans le fil (côté serveur) + filtres sur les résultats
  bool _searching = false;
  final _searchController = TextEditingController();
  String _searchQuery = '';
  List<ChatMessage>? _searchResults;
  bool _searchLoading = false;
  Timer? _searchDebounce;
  String _typeFilter = 'all';
  String? _authorFilter;
  String _periodFilter = 'all';

  // Pagination : pages de messages plus anciens chargées à la demande
  final List<ChatMessage> _olderMessages = [];
  bool _loadingOlder = false;
  bool _noMoreOlder = false;

  // Enregistrement vocal en cours
  bool _recording = false;
  Timer? _recordTimer;
  int _recordSeconds = 0;
  AudioEncoder _activeEncoder = AudioEncoder.opus;
  String _recordMimeType = 'audio/webm';
  String _recordExt = 'webm';

  // Temps réel : un canal Supabase par conversation ouverte.
  RealtimeChannel? _realtimeChannel;
  SupabaseClient? _realtimeClient;
  Timer? _realtimeDebounce;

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
    // Marque la conversation comme lue à l'ouverture. Le `microtask` évite
    // de toucher au `ref` pendant la construction du widget ; le garde
    // `mounted` couvre le cas d'un écran quitté immédiatement.
    Future.microtask(() async {
      if (!mounted) return;
      try {
        await ref
            .read(messagingRepositoryProvider)
            .markRead(widget.conversationId);
      } catch (e) {
        debugPrint('Marquage de la conversation comme lue impossible : $e');
      }
    });
    _subscribeRealtime();
  }

  /// Écoute les nouveaux messages et réactions de cette conversation.
  ///
  /// Sans cela, il fallait envoyer un message ou changer d'écran pour voir
  /// arriver ceux des autres membres.
  void _subscribeRealtime() {
    final client = ref.read(supabaseClientProvider);
    _realtimeClient = client;
    final channel = client.channel('chat:${widget.conversationId}');

    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'messages',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'conversation_id',
        value: widget.conversationId,
      ),
      callback: (_) => _onRealtimeChange(markRead: true, scroll: true),
    );
    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'message_reactions',
      callback: (_) => _onRealtimeChange(markRead: false, scroll: false),
    );
    channel.subscribe();
    _realtimeChannel = channel;
  }

  void _onRealtimeChange({
    required bool markRead,
    required bool scroll,
  }) {
    if (!mounted) return;
    final atBottom = !_scrollController.hasClients ||
        _scrollController.position.pixels <= 80;
    _realtimeDebounce?.cancel();
    _realtimeDebounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      ref.invalidate(chatMessagesProvider(widget.conversationId));
      ref.invalidate(conversationsProvider);
      if (markRead) {
        ref
            .read(messagingRepositoryProvider)
            .markRead(widget.conversationId)
            .catchError((Object error) {
              debugPrint('markRead (realtime) failed: $error');
            });
      }
      if (scroll && atBottom) {
        Future<void>.delayed(const Duration(milliseconds: 350), () {
          if (mounted) _scrollToBottom();
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    _composerFocus.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _recordTimer?.cancel();
    _searchDebounce?.cancel();
    _realtimeDebounce?.cancel();
    final channel = _realtimeChannel;
    if (channel != null) {
      _realtimeClient?.removeChannel(channel);
    }
    _recorder.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    // Liste inversée : le bas de la conversation correspond à l'offset 0.
    final atBottom = position.pixels <= 140;
    // Ne reconstruit que si l'état change vraiment : sinon chaque
    // notification de scroll relançait un setState au repos, ce qui
    // rendait le défilement saccadé.
    final shouldShowJump = !atBottom;
    if (_showJumpButton != shouldShowJump) {
      setState(() => _showJumpButton = shouldShowJump);
    }
    // Près du haut du fil (vieux messages) : charge la page suivante.
    final nearTop = position.pixels >= position.maxScrollExtent - 320;
    if (nearTop &&
        canLoadMoreOlder &&
        !_loadingOlder &&
        !_searching &&
        _searchQuery.isEmpty) {
      _loadOlderMessages();
    }
  }

  bool get canLoadMoreOlder =>
      !_noMoreOlder &&
      ((ref.read(chatMessagesProvider(widget.conversationId)).value?.hasMore ??
              false) ||
          _olderMessages.isNotEmpty);

  void _scrollToBottom({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      if (animate && !appReducesMotion(context)) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
        );
      } else {
        _scrollController.jumpTo(0);
      }
    });
  }

  /// Fusionne les pages anciennes avec la dernière page reçue,
  /// dans l'ordre chronologique et sans doublon.
  List<ChatMessage> _mergedMessages(MessagePage page) {
    if (_olderMessages.isEmpty) return page.messages;
    final seen = page.messages.map((m) => m.id).toSet();
    return [
      ..._olderMessages.where((m) => !seen.contains(m.id)),
      ...page.messages,
    ];
  }

  /// Charge la page de messages plus anciens que le plus ancien connu.
  Future<void> _loadOlderMessages() async {
    if (_loadingOlder || _noMoreOlder) return;
    final page = ref.read(chatMessagesProvider(widget.conversationId)).value;
    final loaded = page == null ? _olderMessages : _mergedMessages(page);
    if (loaded.isEmpty) {
      setState(() => _noMoreOlder = true);
      return;
    }

    final oldest = loaded.first.createdAt;
    setState(() => _loadingOlder = true);
    try {
      final older = await ref
          .read(messagingRepositoryProvider)
          .fetchMessages(widget.conversationId, before: oldest);
      if (!mounted) return;
      setState(() {
        _loadingOlder = false;
        if (older.messages.isEmpty || !older.hasMore) {
          _noMoreOlder = true;
        }
        final known = {
          ..._olderMessages.map((m) => m.id),
          ...loaded.map((m) => m.id),
        };
        _olderMessages.insertAll(
          0,
          older.messages.where((m) => !known.contains(m.id)),
        );
      });
    } catch (_) {
      if (mounted) {
        setState(() => _loadingOlder = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.chatLoadError)),
        );
      }
    }
  }

  /// Recherche débouncée dans tout le fil (y compris l'historique
  /// non encore paginé), côté serveur.
  void _onSearchChanged(String value) {
    final query = value.trim();
    setState(() {
      _searchQuery = query.toLowerCase();
      _authorFilter = null;
      _searchLoading = query.isNotEmpty;
      if (query.isEmpty) _searchResults = null;
    });
    _searchDebounce?.cancel();
    if (query.isEmpty) return;
    _searchDebounce = Timer(const Duration(milliseconds: 350), _runSearch);
  }

  Future<void> _runSearch() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;
    try {
      final results = await ref
          .read(messagingRepositoryProvider)
          .searchMessages(widget.conversationId, query);
      if (!mounted || _searchController.text.trim() != query) return;
      setState(() {
        _searchResults = results;
        _searchLoading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _searchLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Recherche impossible.')),
        );
      }
    }
  }

  /// Filtre du fil par type de contenu (indépendant de la recherche).
  List<ChatMessage> _filterByMediaType(List<ChatMessage> messages) {
    if (_typeFilter == 'all') return messages;
    return messages.where((m) {
      final kind = m.media?.kind;
      return switch (_typeFilter) {
        'text' => kind == null && (m.body?.isNotEmpty ?? false),
        'image' => kind == 'image',
        'video' => kind == 'video',
        'audio' => kind == 'audio',
        'file' => kind == 'file',
        _ => true,
      };
    }).toList();
  }

  /// Applique les filtres (type de contenu, auteur, période)
  /// aux résultats de recherche.
  List<ChatMessage> _filterSearchResults(List<ChatMessage> results) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return results.where((m) {
      if (_authorFilter != null && m.authorId != _authorFilter) return false;

      final mediaKind = m.media?.kind;
      final matchesType = switch (_typeFilter) {
        'all' => true,
        'text' => mediaKind == null && (m.body?.isNotEmpty ?? false),
        'image' => mediaKind == 'image',
        'video' => mediaKind == 'video',
        'audio' => mediaKind == 'audio',
        'file' => mediaKind == 'file',
        _ => true,
      };
      if (!matchesType) return false;

      if (_periodFilter != 'all') {
        final day = DateTime(
          m.createdAt.toLocal().year,
          m.createdAt.toLocal().month,
          m.createdAt.toLocal().day,
        );
        final diff = today.difference(day).inDays;
        if (_periodFilter == 'today' && diff != 0) return false;
        if (_periodFilter == 'week' && (diff < 0 || diff > 7)) return false;
      }
      return true;
    }).toList();
  }

  /// Pré-remplit le composeur (amorces de conversation, réponses rapides).
  void _prefillComposer(String text) {
    _controller
      ..text = text
      ..selection = TextSelection.collapsed(offset: text.length);
    _composerFocus.requestFocus();
  }

  /// Fiche d'identité de la discussion : chiffres et raccourcis.
  void _showConversationInfo(List<ChatMessage> messages, String? circleId) {
    final participants = messages.map((m) => m.authorId).toSet().length;
    final mediaCount = messages.where((m) => m.media != null).length;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: false,
      isScrollControlled: true,
      builder: (sheetContext) {
        final colors = Theme.of(sheetContext).colorScheme;
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SheetHandle(),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _ConversationAvatar(
                      name: widget.title,
                      size: 56,
                      seed: widget.title.length,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: Theme.of(sheetContext)
                                .textTheme
                                .headlineSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.isDirect
                                ? 'Discussion privée'
                                : AppLocalizations.of(context)!.chatFamilyDiscussion,
                            style: Theme.of(sheetContext).textTheme.bodySmall
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    StatusPill(
                      label: AppLocalizations.of(context)!.chatPrivate,
                      icon: Icons.lock_outline_rounded,
                      tone: PillTone.success,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  AppLocalizations.of(context)!.chatInfoSubtitle,
                  style: Theme.of(sheetContext).textTheme.bodyMedium
                      ?.copyWith(color: colors.onSurfaceVariant, height: 1.5),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _InfoStat(
                        icon: Icons.forum_outlined,
                        value: '${messages.length}',
                        label: 'Messages',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _InfoStat(
                        icon: Icons.people_outline_rounded,
                        value: '$participants',
                        label: AppLocalizations.of(context)!.chatWrote,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _InfoStat(
                        icon: Icons.photo_library_outlined,
                        value: '$mediaCount',
                        label: AppLocalizations.of(context)!.chatMediaCount,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SurfaceCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const GradientIcon(
                        icon: Icons.auto_awesome_rounded,
                        size: 40,
                        radius: 12,
                        gradient: [
                          AppColors.terracottaSoft,
                          AppColors.terracotta,
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context)!.chatInfoHint,
                          style: Theme.of(sheetContext).textTheme.bodySmall
                              ?.copyWith(
                                color: colors.onSurfaceVariant,
                                height: 1.45,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (circleId != null) ...[
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _createDocument(circleId);
                      },
                      icon: const Icon(Icons.edit_note_rounded, size: 20),
                      label: Text(AppLocalizations.of(context)!.chatWriteCircleDocument),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        context.push('/circles/$circleId/documents');
                      },
                      icon: const Icon(
                        Icons.auto_stories_outlined,
                        size: 19,
                      ),
                      label: Text(AppLocalizations.of(context)!.chatViewDocuments),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      setState(() => _searching = true);
                    },
                    icon: const Icon(Icons.search_rounded, size: 19),
                    label: Text(AppLocalizations.of(context)!.chatSearchInDiscussion),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Envoie le texte du composeur, éventuellement en réponse à [_replyTo].
  /// Après succès : le champ est vidé, la citation annulée, le fil
  /// rechargé (`invalidate`) et on revient en bas de conversation.
  Future<void> _send() async {
    final body = _controller.text.trim();
    if (body.isEmpty || _sending) return;
    if (!await ensurePremium(context, ref)) return;
    setState(() => _sending = true);
    try {
      await ref
          .read(messagingRepositoryProvider)
          .sendMessage(
            conversationId: widget.conversationId,
            body: body,
            replyToId: _replyTo?.id,
          );
      if (!mounted) return;
      _controller.clear();
      setState(() => _replyTo = null);
      ref.invalidate(chatMessagesProvider(widget.conversationId));
      _scrollToBottom();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.chatSendError)),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  /// Modale de pièce jointe : fichier classique ou document familial.
  ///
  /// Le document familial n'est proposé que dans le chat d'un cercle
  /// ([circleId] non nul) : un document est toujours rattaché à un cercle.
  Future<void> _openAttachSheet(String? circleId) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final colors = Theme.of(sheetContext).colorScheme;
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
                  child: Text(
                    'Partager dans la discussion',
                    style: Theme.of(sheetContext).textTheme.titleLarge,
                  ),
                ),
                _AttachOption(
                  icon: Icons.photo_library_outlined,
                  title: AppLocalizations.of(context)!.chatAttachTitle,
                  subtitle: AppLocalizations.of(context)!.chatAttachSubtitle,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _attach();
                  },
                ),
                if (circleId != null)
                  _AttachOption(
                    icon: Icons.edit_note_rounded,
                    title: AppLocalizations.of(context)!.chatWriteDocument,
                    subtitle:
                        'Titre, mise en forme… puis partage dans la discussion',
                    accent: colors.primary,
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _createDocument(circleId);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Crée un document dans le cercle et le partage dans le chat (D-44).
  Future<void> _createDocument(String circleId) async {
    if (!await ensurePremium(context, ref)) return;
    if (!mounted) return;
    final created = await showDocumentComposer(
      context,
      ref,
      circleId: circleId,
    );
    if (!mounted || !created) return;
    ref.invalidate(chatMessagesProvider(widget.conversationId));
    _scrollToBottom();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.chatDocumentAdded),
      ),
    );
  }

  /// Ouvre le sélecteur de fichiers, demande une éventuelle légende,
  /// puis envoie le média via `MessagingRepository.sendMedia`
  /// (upload Storage + insert `media_assets` + insert `messages`).
  Future<void> _attach() async {
    if (!await ensurePremium(context, ref)) return;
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
      if (!mounted) return;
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
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.chatCaptionLabel,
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

  /// Démarre ou arrête l'enregistrement vocal (un appui = toggle).
  /// Gère : permission micro, choix du codec supporté par le navigateur,
  /// et le timer d'affichage de la durée. Le fichier part ensuite dans
  /// `_stopAndSendRecording` (uploadé comme un média 'audio').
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
            SnackBar(content: Text(AppLocalizations.of(context)!.chatMicDenied)),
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
      // Si l'écran a été quitté pendant le démarrage, ne pas toucher au
      // State (le recorder a déjà été libéré dans dispose()).
      if (!mounted) return;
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
    if (!await ensurePremium(context, ref)) return;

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
      if (!mounted) return;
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
          SnackBar(content: Text(AppLocalizations.of(context)!.chatDownloadError)),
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
    // Le cercle permet de proposer la création d'un document familial.
    final circleId = ref
        .watch(conversationCircleIdProvider(widget.conversationId))
        .value;
    return Container(
      key: const ValueKey('composer'),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _ComposerIconButton(
            icon: Icons.attach_file_rounded,
            tooltip: AppLocalizations.of(context)!.chatAttachFile,
            onPressed: _sending ? null : () => _openAttachSheet(circleId),
          ),
          // Raccourci direct visible (hors très petits écrans, où la modale
          // « Joindre » reste le point d'entrée).
          if (circleId != null && MediaQuery.sizeOf(context).width >= 320)
            _ComposerIconButton(
              icon: Icons.edit_note_rounded,
              tooltip: AppLocalizations.of(context)!.chatWriteDocument,
              onPressed: _sending ? null : () => _createDocument(circleId),
            ),
          const SizedBox(width: 2),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _composerFocus,
              minLines: 1,
              maxLines: 5,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              style: Theme.of(context).textTheme.bodyMedium,
              decoration: InputDecoration(
                // Sur écran étroit, l'indicatif long se coupe mot à mot.
                hintText: MediaQuery.sizeOf(context).width < 360
                    ? AppLocalizations.of(context)!.chatShortHint
                    : (widget.isDirect
                          ? AppLocalizations.of(context)!.chatComposerPrivateHint
                          : AppLocalizations.of(context)!.chatComposerHint),
                filled: false,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 13,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(width: 2),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, _) {
              final hasText = value.text.trim().isNotEmpty;
              return AnimatedSwitcher(
                duration: appMotion(context, const Duration(milliseconds: 180)),
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutBack,
                  ),
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: hasText
                    ? Padding(
                        key: const ValueKey('send'),
                        padding: const EdgeInsets.only(left: 2),
                        child: IconButton(
                          tooltip: AppLocalizations.of(context)!.chatSend,
                          onPressed: _sending ? null : _send,
                          style: IconButton.styleFrom(
                            backgroundColor: colors.primary,
                            foregroundColor: colors.onPrimary,
                            disabledBackgroundColor: colors.primary.withValues(
                              alpha: 0.5,
                            ),
                            minimumSize: const Size(46, 46),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 2,
                            shadowColor: colors.primary.withValues(alpha: 0.35),
                          ),
                          icon: _sending
                              ? SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: colors.onPrimary,
                                  ),
                                )
                              : LivelyIcon(
                                  icon: Icons.arrow_upward_rounded,
                                  size: 21,
                                  color: colors.onPrimary,
                                ),
                        ),
                      )
                    : Padding(
                        key: const ValueKey('mic'),
                        padding: const EdgeInsets.only(left: 2),
                        child: _ComposerIconButton(
                          icon: Icons.mic_none_rounded,
                          tooltip: AppLocalizations.of(context)!.chatVoiceMessage,
                          onPressed: _sending ? null : _toggleRecording,
                        ),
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
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.secondaryContainer,
            Color.alphaBlend(
              colors.secondary.withValues(alpha: 0.18),
              colors.secondaryContainer,
            ),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colors.secondary.withValues(alpha: 0.55)),
        boxShadow: [
          BoxShadow(
            color: colors.secondary.withValues(alpha: 0.12),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Annuler l’enregistrement',
            icon: Icon(Icons.delete_outline_rounded, color: colors.error),
            style: IconButton.styleFrom(
              backgroundColor: colors.surfaceContainerLowest.withValues(
                alpha: 0.65,
              ),
              minimumSize: const Size(44, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: _cancelRecording,
          ),
          const SizedBox(width: 6),
          const PulseDot(size: 9, color: AppColors.terracottaInk),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Enregistrement en cours',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(color: colors.onSecondaryContainer),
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
              borderRadius: BorderRadius.circular(11),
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
          IconButton(
            tooltip: 'Envoyer le vocal',
            icon: const Icon(Icons.arrow_upward_rounded, size: 21),
            style: IconButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              minimumSize: const Size(46, 46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: _stopAndSendRecording,
          ),
        ],
      ),
    );
  }

  /// Ajoute ou retire une de mes réactions sur un message.
  Future<void> _toggleReaction(ChatMessage message, String emoji) async {
    if (!await ensurePremium(context, ref)) return;
    if (!mounted) return;
    try {
      await ref
          .read(messagingRepositoryProvider)
          .toggleReaction(message.id, emoji);
      if (!mounted) return;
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
      if (!mounted) return;
      ref.invalidate(chatMessagesProvider(widget.conversationId));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Modification impossible.')),
        );
      }
    }
  }

  Future<void> _reportMessage(ChatMessage message) async {
    final reason = TextEditingController();
    final details = TextEditingController();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Signaler ce message'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: reason,
              maxLength: 120,
              decoration: const InputDecoration(labelText: 'Motif'),
            ),
            TextField(
              controller: details,
              maxLength: 500,
              maxLines: 3,
              decoration: InputDecoration(labelText: AppLocalizations.of(context)!.chatDetails),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Signaler'),
          ),
        ],
      ),
    );
    final text = reason.text.trim();
    final more = details.text.trim();
    reason.dispose();
    details.dispose();
    if (accepted != true || text.isEmpty) return;
    try {
      await ref.read(adminBackofficeRepositoryProvider).reportContent(
            entityType: 'message',
            entityId: message.id,
            reason: text,
            details: more.isEmpty ? null : more,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Signalement transmis.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Signalement impossible.')),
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
        final preview = _messagePreview(message);
        final time =
            '${message.createdAt.toLocal().hour.toString().padLeft(2, '0')}:'
            '${message.createdAt.toLocal().minute.toString().padLeft(2, '0')}';
        final seed = message.authorName.runes.fold<int>(
          0,
          (sum, rune) => sum + rune,
        );

        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    UserAvatar(
                      name: message.authorName,
                      imageUrl: message.authorAvatarUrl,
                      size: 38,
                      seed: seed,
                      circular: true,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            message.authorName,
                            style: Theme.of(sheetContext).textTheme.titleSmall,
                          ),
                          Text(
                            time,
                            style: Theme.of(sheetContext).textTheme.labelSmall
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    StatusPill(
                      label: message.isMine ? 'Votre message' : 'Message',
                      tone: PillTone.neutral,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 3,
                        height: 32,
                        decoration: BoxDecoration(
                          color: colors.secondary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          preview,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(sheetContext).textTheme.bodySmall
                              ?.copyWith(
                                color: colors.onSurfaceVariant,
                                height: 1.4,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  AppLocalizations.of(context)!.chatReact,
                  style: Theme.of(sheetContext).textTheme.labelMedium
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                if (message.reactions.any((r) => r.mine)) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Une seule réaction : en choisir une autre remplacera '
                    'la vôtre.',
                    style: Theme.of(sheetContext).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant.withValues(alpha: 0.8),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final emoji in const [
                      '❤️',
                      '😂',
                      '👍',
                      '😮',
                      '😢',
                      '🙏',
                    ])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(15),
                            onTap: () {
                              Navigator.pop(sheetContext);
                              _toggleReaction(message, emoji);
                            },
                            child: Container(
                              height: 46,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color:
                                    message.reactions.any(
                                      (r) => r.emoji == emoji && r.mine,
                                    )
                                    ? colors.secondaryContainer
                                    : colors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                  color:
                                      message.reactions.any(
                                        (r) => r.emoji == emoji && r.mine,
                                      )
                                      ? colors.secondary
                                      : colors.outlineVariant.withValues(
                                          alpha: 0.6,
                                        ),
                                ),
                              ),
                              child: Text(
                                emoji,
                                style: const TextStyle(fontSize: 22),
                              ),
                            ),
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
                  title: Text(AppLocalizations.of(sheetContext)!.chatReply),
                  onTap: () {
                    setState(() => _replyTo = message);
                    Navigator.pop(sheetContext);
                  },
                ),
                if (message.isMine) ...[
                  // Un document partagé n'a pas de texte à éditer : on masque
                  // « Modifier » pour ne pas ajouter un corps à la carte.
                  if (message.kind != 'document')
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      leading: const Icon(Icons.edit_outlined),
                      title: Text(AppLocalizations.of(sheetContext)!.chatEdit),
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
                      AppLocalizations.of(sheetContext)!.chatDelete,
                      style: TextStyle(color: colors.error),
                    ),
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      try {
                        await ref
                            .read(messagingRepositoryProvider)
                            .deleteMessage(message);
                        if (!mounted) return;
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
                if (!message.isMine)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    leading: Icon(Icons.flag_outlined, color: colors.error),
                    title: Text(
                      AppLocalizations.of(sheetContext)!.chatReport,
                      style: TextStyle(color: colors.error),
                    ),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _reportMessage(message);
                    },
                  ),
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
    final page = messages.value;
    final allMessages = page == null
        ? const <ChatMessage>[]
        : _mergedMessages(page);
    final searchResults = _searchQuery.isEmpty
        ? const <ChatMessage>[]
        : _filterSearchResults(_searchResults ?? const []);
    // `null` en discussion privée : pas de document familial possible.
    final circleId = ref
        .watch(conversationCircleIdProvider(widget.conversationId))
        .value;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 78,
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: Border(
          bottom: BorderSide(
            color: colors.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        titleSpacing: 0,
        title: _ChatHeader(
          title: widget.title,
          isDirect: widget.isDirect,
          searching: _searching,
          searchController: _searchController,
          searchQuery: _searchQuery,
          resultCount: searchResults.length,
          searchLoading: _searchLoading,
          onSearchChanged: (value) =>
              setState(() => _searchQuery = value.trim().toLowerCase()),
          onToggleSearch: () => setState(() {
            _searching = !_searching;
            if (!_searching) {
              _searchDebounce?.cancel();
              _searchController.clear();
              _onSearchChanged('');
              _typeFilter = 'all';
              _periodFilter = 'all';
            }
          }),
          onOpenInfo: () => _showConversationInfo(allMessages, circleId),
        ),
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              if (_searching && _searchQuery.isNotEmpty)
                _SearchFiltersBar(
                  results: _searchResults ?? const [],
                  typeFilter: _typeFilter,
                  authorFilter: _authorFilter,
                  periodFilter: _periodFilter,
                  onTypeChanged: (v) => setState(() => _typeFilter = v),
                  onAuthorChanged: (v) =>
                      setState(() => _authorFilter = v),
                  onPeriodChanged: (v) =>
                      setState(() => _periodFilter = v),
                ),
              if (!_searching || _searchQuery.isEmpty)
                _ThreadTypeFilterBar(
                  typeFilter: _typeFilter,
                  onTypeChanged: (v) => setState(() => _typeFilter = v),
                ),
              Expanded(
                child: messages.when(
                  loading: () => const _ChatSkeleton(),
                  error: (error, _) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: ErrorState(
                          message: 'Impossible de charger les messages pour le moment.',
                          onRetry: () => ref.invalidate(
                            chatMessagesProvider(widget.conversationId),
                          ),
                        ),
                      ),
                    ),
                  ),
                  data: (messagePage) {
                    final loadedMessages = _mergedMessages(messagePage);
                    final chronological = _searchQuery.isEmpty
                        ? _filterByMediaType(loadedMessages)
                        : searchResults;

                    if (_searchQuery.isNotEmpty && _searchLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (chronological.isEmpty) {
                      if (_searchQuery.isEmpty && _typeFilter == 'all') {
                        return _EmptyThread(
                          title: widget.title,
                          onGreet: () =>
                              _prefillComposer('Bonjour la famille 👋'),
                          onPhoto: _attach,
                          onVoice: _toggleRecording,
                          onDocument: circleId == null
                              ? null
                              : () => _createDocument(circleId),
                        );
                      }
                      if (_searchQuery.isEmpty) {
                        return _EmptyMediaFilter(
                          typeFilter: _typeFilter,
                          onReset: () => setState(() => _typeFilter = 'all'),
                        );
                      }
                      return _EmptySearch(
                        query: _searchQuery,
                        onClear: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      );
                    }

                    // En recherche, les résultats se lisent du haut vers le
                    // bas : ils ne sont pas ancrés en bas comme le fil.
                    if (_searchQuery.isNotEmpty) {
                      return Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 960),
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                            itemCount: searchResults.length + 1,
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                return _SearchSummary(
                                  query: _searchQuery,
                                  count: searchResults.length,
                                );
                              }
                              final message = searchResults[index - 1];
                              final showDate =
                                  index == 1 ||
                                  !_sameDay(
                                    searchResults[index - 2].createdAt,
                                    message.createdAt,
                                  );
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (showDate)
                                    _DateDivider(date: message.createdAt),
                                  FadeSlideIn(
                                    key: ValueKey('search-${message.id}'),
                                    duration: const Duration(milliseconds: 300),
                                    offset: const Offset(0, 0.02),
                                    child: _Bubble(
                                      message: message,
                                      firstInGroup: true,
                                      lastInGroup: true,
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
                        ),
                      );
                    }

                    final visible = chronological.reversed.toList();
                    final showIntro = _searchQuery.isEmpty;
                    final participantCount = loadedMessages
                        .map((m) => m.authorId)
                        .toSet()
                        .length;
                    // Pagination : on peut remonter tant que la dernière
                    // page chargée annonce d'autres messages plus anciens.
                    final canLoadMore =
                        !_noMoreOlder &&
                        (messagePage.hasMore || _olderMessages.isNotEmpty);

                    return Stack(
                      children: [
                        if (showIntro)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: Align(
                                alignment: Alignment.topCenter,
                                child: Opacity(
                                  opacity: 0.055,
                                  child: SvgPicture.asset(
                                    'assets/illustrations/together_gsr6.svg',
                                    height: 320,
                                    fit: BoxFit.fitWidth,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 960),
                            child: Stack(
                              children: [
                                ListView.builder(
                                  controller: _scrollController,
                                  reverse: true,
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    18,
                                    16,
                                    24,
                                  ),
                                  itemCount: visible.length +
                                      (showIntro ? 1 : 0) +
                                      (canLoadMore ? 1 : 0),
                                  itemBuilder: (context, index) {
                                    // Les indices au-delà des messages
                                    // désignent le haut du fil : d'abord
                                    // la carte d'intro, puis le bouton
                                    // « charger les messages précédents ».
                                    if (index >= visible.length) {
                                      final introIndex = visible.length;
                                      final loadMoreIndex = introIndex +
                                          (showIntro ? 1 : 0);
                                      if (showIntro && index == introIndex) {
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 18,
                                          ),
                                          child: _ThreadIntro(
                                            title: widget.title,
                                            messageCount:
                                                loadedMessages.length,
                                            participantCount:
                                                participantCount,
                                            onGreet: () => _prefillComposer(
                                              'Bonjour la famille 👋',
                                            ),
                                            onPhoto: _attach,
                                            onVoice: _toggleRecording,
                                            onDocument: circleId == null
                                                ? null
                                                : () =>
                                                    _createDocument(circleId),
                                          ),
                                        );
                                      }
                                      if (canLoadMore &&
                                          index == loadMoreIndex) {
                                        return _LoadOlderTile(
                                          loading: _loadingOlder,
                                          onTap: _loadOlderMessages,
                                        );
                                      }
                                      return const SizedBox.shrink();
                                    }

                                    final message = visible[index];
                                    final chronoIndex =
                                        chronological.length - 1 - index;
                                    final older = chronoIndex > 0
                                        ? chronological[chronoIndex - 1]
                                        : null;
                                    final newer =
                                        chronoIndex < chronological.length - 1
                                        ? chronological[chronoIndex + 1]
                                        : null;
                                    final firstOfDay =
                                        older == null ||
                                        !_sameDay(
                                          older.createdAt,
                                          message.createdAt,
                                        );
                                    final firstInGroup =
                                        older == null ||
                                        older.authorId != message.authorId ||
                                        firstOfDay ||
                                        message.createdAt
                                                .difference(older.createdAt)
                                                .inMinutes
                                                .abs() >
                                            5;
                                    final lastInGroup =
                                        newer == null ||
                                        newer.authorId != message.authorId ||
                                        !_sameDay(
                                          newer.createdAt,
                                          message.createdAt,
                                        ) ||
                                        newer.createdAt
                                                .difference(message.createdAt)
                                                .inMinutes
                                                .abs() >
                                            5;

                                    final bubble = RepaintBoundary(
                                      key: ValueKey('message-${message.id}'),
                                      child: _Bubble(
                                        message: message,
                                        firstInGroup: firstInGroup,
                                        lastInGroup: lastInGroup,
                                        onLongPress: () =>
                                            _onLongPress(message),
                                        onMediaDownload: (media) =>
                                            _downloadMedia(media, context),
                                        onReact: (emoji) =>
                                            _toggleReaction(message, emoji),
                                      ),
                                    );

                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        if (firstOfDay)
                                          _DateDivider(date: message.createdAt),
                                        // Seul le message le plus récent
                                        // s'anime : pas de rafale de 40
                                        // animations à l'ouverture du fil.
                                        if (index == 0)
                                          FadeSlideIn(
                                            key: ValueKey(
                                              'newest-${message.id}',
                                            ),
                                            duration: const Duration(
                                              milliseconds: 280,
                                            ),
                                            offset: const Offset(0, 0.035),
                                            child: bubble,
                                          )
                                        else
                                          bubble,
                                      ],
                                    );
                                  },
                                ),
                                Positioned(
                                  right: 18,
                                  bottom: 14,
                                  // Sans ce garde, le bouton invisible (opacité 0)
                                  // resterait cliquable et avalerait les gestes
                                  // dans le coin bas-droit de la liste.
                                  child: IgnorePointer(
                                    ignoring: !_showJumpButton,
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
                                ),
                              ],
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
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                    child: AnimatedSwitcher(
                      duration: appMotion(
                        context,
                        const Duration(milliseconds: 220),
                      ),
                      child: _recording
                          ? _buildRecordingBar()
                          : TourAnchor(
                              id: 'chat_composer',
                              child: _buildComposer(),
                            ),
                    ),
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

/// Barre d'en-tête : retour, identité du salon, recherche et infos.
class _ChatHeader extends StatelessWidget {
  const _ChatHeader({
    required this.title,
    required this.isDirect,
    required this.searching,
    required this.searchController,
    required this.searchQuery,
    required this.resultCount,
    required this.searchLoading,
    required this.onSearchChanged,
    required this.onToggleSearch,
    required this.onOpenInfo,
  });

  final String title;
  final bool isDirect;
  final bool searching;
  final TextEditingController searchController;
  final String searchQuery;
  final int resultCount;
  final bool searchLoading;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onToggleSearch;
  final VoidCallback? onOpenInfo;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 0, 12, 0),
          child: searching
              ? Row(
                  children: [
                    _HeaderIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Fermer la recherche',
                      onPressed: onToggleSearch,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        height: 46,
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: colors.outlineVariant.withValues(alpha: 0.7),
                          ),
                        ),
                        child: TextField(
                          controller: searchController,
                          autofocus: true,
                          textInputAction: TextInputAction.search,
                          onChanged: onSearchChanged,
                          style: Theme.of(context).textTheme.bodyMedium,
                          decoration: InputDecoration(
                            hintText: AppLocalizations.of(context)!.chatSearchHint,
                            filled: false,
                            isDense: true,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 13,
                            ),
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              size: 20,
                              color: colors.onSurfaceVariant,
                            ),
                            prefixIconConstraints: const BoxConstraints(
                              minWidth: 42,
                            ),
                            suffixIcon: searchQuery.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Effacer',
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                    ),
                                    onPressed: () {
                                      searchController.clear();
                                      onSearchChanged('');
                                    },
                                  ),
                          ),
                        ),
                      ),
                    ),
                    if (searchLoading)
                      const Padding(
                        padding: EdgeInsets.only(right: 10),
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    else if (searchQuery.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      StatusPill(
                        label: '$resultCount',
                        icon: Icons.manage_search_rounded,
                        tone: resultCount > 0
                            ? PillTone.success
                            : PillTone.neutral,
                      ),
                    ],
                  ],
                )
              : Row(
                  children: [
                    // Lien direct : le chat plein écran revient aux discussions.
                    const SoftBackButton(fallbackLocation: '/conversations'),
                    const SizedBox(width: 8),
                    _ConversationAvatar(
                      name: title,
                      size: 44,
                      seed: title.length,
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: AppColors.terracotta,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  isDirect
                                      ? 'Discussion privée'
                                      : AppLocalizations.of(context)!.chatFamilyDiscussion,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: colors.onSurfaceVariant,
                                        fontWeight: FontWeight.w500,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    _HeaderIconButton(
                      icon: Icons.search_rounded,
                      tooltip: 'Rechercher',
                      onPressed: onToggleSearch,
                    ),
                    const SizedBox(width: 7),
                    _HeaderIconButton(
                      icon: Icons.info_outline_rounded,
                      tooltip: AppLocalizations.of(context)!.chatInfoTooltip,
                      onPressed: onOpenInfo,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Avatar de cercle avec pastille « famille ».
class _ConversationAvatar extends StatelessWidget {
  const _ConversationAvatar({
    required this.name,
    required this.size,
    required this.seed,
  });

  final String name;
  final double size;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        InitialsAvatar(name: name, size: size, seed: seed),
        Positioned(
          right: -3,
          bottom: -3,
          child: Container(
            width: size * 0.4,
            height: size * 0.4,
            decoration: BoxDecoration(
              color: colors.secondaryContainer,
              shape: BoxShape.circle,
              border: Border.all(color: colors.surface, width: 2),
            ),
            child: Icon(
              Icons.favorite_rounded,
              size: size * 0.19,
              color: colors.onSecondaryContainer,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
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
      icon: LivelyIcon(icon: icon, size: 20),
      style: IconButton.styleFrom(
        backgroundColor: colors.surfaceContainerLowest,
        foregroundColor: colors.onSurface,
        disabledBackgroundColor: colors.surfaceContainerLowest.withValues(
          alpha: 0.6,
        ),
        disabledForegroundColor: colors.onSurfaceVariant.withValues(alpha: 0.5),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.65)),
        minimumSize: const Size(42, 42),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

/// Carte d'accueil du fil : identité, promesse et amorces de conversation.
/// Option de la modale « Partager dans la discussion ».
class _AttachOption extends StatelessWidget {
  const _AttachOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.accent,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tone = accent ?? colors.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: colors.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: tone.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, size: 21, color: tone),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ThreadIntro extends StatelessWidget {
  const _ThreadIntro({
    required this.title,
    required this.messageCount,
    required this.participantCount,
    required this.onGreet,
    required this.onPhoto,
    required this.onVoice,
    this.onDocument,
  });

  final String title;
  final int messageCount;
  final int participantCount;
  final VoidCallback onGreet;
  final VoidCallback onPhoto;
  final VoidCallback onVoice;

  /// `null` en discussion privée : la création de document est réservée
  /// aux cercles (le document doit y être rattaché).
  final VoidCallback? onDocument;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colors.surfaceContainerLowest,
                Color.alphaBlend(
                  colors.secondary.withValues(alpha: 0.10),
                  colors.surfaceContainerLow,
                ),
              ],
            ),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: colors.secondary.withValues(alpha: 0.25)),
            boxShadow: [
              BoxShadow(
                color: colors.shadow.withValues(alpha: 0.06),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: -42,
                top: -52,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.secondary.withValues(alpha: 0.10),
                  ),
                ),
              ),
              Positioned(
                right: 30,
                bottom: -54,
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.secondary.withValues(alpha: 0.18),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _ConversationAvatar(
                        name: title,
                        size: 46,
                        seed: title.length,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.chatRoomTitle,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontSize: 19),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              AppLocalizations.of(context)!.chatRoomCount(messageCount, participantCount),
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
                  const SizedBox(height: 12),
                  Text(
                    AppLocalizations.of(context)!.chatRoomSubtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      StatusPill(
                        label: AppLocalizations.of(context)!.chatPrivateSpace,
                        icon: Icons.lock_outline_rounded,
                        tone: PillTone.success,
                      ),
                      _StarterChip(
                        emoji: '👋',
                        label: AppLocalizations.of(context)!.chatStarterHello,
                        onTap: onGreet,
                      ),
                      _StarterChip(
                        emoji: '📸',
                        label: AppLocalizations.of(context)!.chatStarterPhoto,
                        onTap: onPhoto,
                      ),
                      _StarterChip(
                        emoji: '🎙️',
                        label: AppLocalizations.of(context)!.chatStarterVoice,
                        onTap: onVoice,
                      ),
                      if (onDocument != null)
                        _StarterChip(
                          emoji: '✍️',
                          label: AppLocalizations.of(context)!.chatWriteDocument,
                          onTap: onDocument!,
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Amorces de conversation : préremplissent le composeur ou ouvrent un média.
class _StarterChip extends StatelessWidget {
  const _StarterChip({
    required this.emoji,
    required this.label,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerLowest.withValues(alpha: 0.9),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.7),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 14)),
              const SizedBox(width: 6),
              Text(label, style: Theme.of(context).textTheme.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}

/// Conversation sans aucun message.
class _EmptyThread extends StatelessWidget {
  const _EmptyThread({
    required this.title,
    required this.onGreet,
    required this.onPhoto,
    required this.onVoice,
    this.onDocument,
  });

  final String title;
  final VoidCallback onGreet;
  final VoidCallback onPhoto;
  final VoidCallback onVoice;
  final VoidCallback? onDocument;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                'assets/illustrations/hey-chat_lo3e.svg',
                height: 190,
              ),
              const SizedBox(height: 20),
              Text(
                AppLocalizations.of(context)!.chatRoomTitle,
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                '${AppLocalizations.of(context)!.chatReadyTitle(title)} '
                '${AppLocalizations.of(context)!.chatReadySubtitle}',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: colors.onSurfaceVariant, height: 1.55),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  _StarterChip(
                    emoji: '👋',
                    label: 'Dire bonjour',
                    onTap: onGreet,
                  ),
                  _StarterChip(
                    emoji: '📸',
                    label: 'Partager une photo',
                    onTap: onPhoto,
                  ),
                  _StarterChip(
                    emoji: '🎙️',
                    label: 'Envoyer un vocal',
                    onTap: onVoice,
                  ),
                  if (onDocument != null)
                    _StarterChip(
                      emoji: '✍️',
                      label: AppLocalizations.of(context)!.chatWriteDocument,
                      onTap: onDocument!,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bandeau récapitulatif des résultats de recherche.
class _SearchSummary extends StatelessWidget {
  const _SearchSummary({required this.query, required this.count});

  final String query;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Center(
        child: SurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.manage_search_rounded,
                size: 18,
                color: colors.secondary,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$count message${count > 1 ? 's' : ''}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: ' pour « $query »'),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Aucun résultat pour la recherche en cours.
class _EmptySearch extends StatelessWidget {
  const _EmptySearch({required this.query, required this.onClear});

  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: SurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHigh,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.search_off_rounded,
                    size: 32,
                    color: colors.secondary,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Aucun message trouvé',
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Aucun message ne correspond à « $query ». Essayez un autre '
                  'mot ou une autre expression.',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.onSurfaceVariant, height: 1.5),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: onClear,
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: const Text('Effacer la recherche'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Petite statistique de la fiche discussion.
class _InfoStat extends StatelessWidget {
  const _InfoStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Column(
        children: [
          Icon(icon, size: 20, color: colors.secondary),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontSize: 19),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w500,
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
    required this.firstInGroup,
    required this.lastInGroup,
    required this.onLongPress,
    required this.onMediaDownload,
    required this.onReact,
  });

  final ChatMessage message;
  final bool firstInGroup;
  final bool lastInGroup;
  final VoidCallback onLongPress;
  final void Function(MessageMedia media) onMediaDownload;
  final void Function(String emoji) onReact;

  /// « 12 déc. · 14:32 » — date courte + heure pour les médias.
  static String _dateTimeLabel(DateTime dt) {
    final l = dt.toLocal();
    const months = [
      'janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin',
      'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.',
    ];
    final hh = l.hour.toString().padLeft(2, '0');
    final mm = l.minute.toString().padLeft(2, '0');
    final now = DateTime.now();
    final sameYear = l.year == now.year;
    final date = sameYear
        ? '${l.day} ${months[l.month - 1]}'
        : '${l.day} ${months[l.month - 1]} ${l.year}';
    return '$date · $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final isMine = message.isMine;
    final colors = Theme.of(context).colorScheme;
    final time =
        '${message.createdAt.toLocal().hour.toString().padLeft(2, '0')}:'
        '${message.createdAt.toLocal().minute.toString().padLeft(2, '0')}';
    // Les médias et les documents affichent aussi la date pour situer
    // l'élément dans le temps.
    final stamp = (message.media != null || message.document != null)
        ? _dateTimeLabel(message.createdAt)
        : time;
    // Les bulles « à moi » contenant une pièce jointe ne reprennent PAS le
    // vert de marque : la photo, la vidéo ou le document doit respirer sur
    // un fond neutre. Seuls les messages texte portent le vert profond.
    final hasAttachment = message.media != null || message.document != null;
    final darkBubble = isMine && !hasAttachment;
    // Pièce jointe seule (sans légende) : la bulle se réduit au média.
    final mediaOnly =
        hasAttachment && (message.body?.trim().isEmpty ?? true);
    final textColor = darkBubble ? AppColors.ivoryStrong : colors.onSurface;
    final secondaryText = darkBubble
        ? Colors.white.withValues(alpha: 0.65)
        : colors.onSurfaceVariant;

    final bubble = GestureDetector(
      onLongPress: onLongPress,
      child: Container(
        margin: EdgeInsets.only(bottom: lastInGroup ? 12 : 3),
        padding: mediaOnly
            ? const EdgeInsets.fromLTRB(6, 6, 6, 5)
            : const EdgeInsets.fromLTRB(14, 10, 13, 8),
        constraints: BoxConstraints(
          maxWidth: math.min(MediaQuery.sizeOf(context).width * 0.78, 540),
        ),
        decoration: BoxDecoration(
          gradient: darkBubble
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.green, AppColors.greenDeep],
                )
              : null,
          color: darkBubble ? null : colors.surfaceContainerLowest,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(isMine || !firstInGroup ? 20 : 7),
            topRight: Radius.circular(!isMine || !firstInGroup ? 20 : 7),
            bottomLeft: Radius.circular(isMine || !lastInGroup ? 20 : 7),
            bottomRight: Radius.circular(!isMine || !lastInGroup ? 20 : 7),
          ),
          border: Border.all(
            color: darkBubble
                ? Colors.white.withValues(alpha: 0.08)
                : colors.outlineVariant.withValues(
                    alpha: hasAttachment ? 0.45 : 0.55,
                  ),
          ),
          boxShadow: [
            BoxShadow(
              color: colors.shadow.withValues(alpha: darkBubble ? 0.12 : 0.04),
              blurRadius: hasAttachment ? 20 : 16,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isMine && firstInGroup)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: AppColors.terracotta,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      message.authorName,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.secondary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            if (message.replyToBody != null || message.replyToAuthor != null)
              Container(
                margin: const EdgeInsets.only(bottom: 7),
                padding: const EdgeInsets.fromLTRB(8, 7, 10, 7),
                decoration: BoxDecoration(
                  color: darkBubble
                      ? Colors.white.withValues(alpha: 0.10)
                      : colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 3,
                      height: 28,
                      decoration: BoxDecoration(
                        color: darkBubble
                            ? AppColors.terracottaSoft
                            : colors.secondary,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (message.replyToAuthor != null)
                            Text(
                              message.replyToAuthor!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: secondaryText,
                                height: 1.3,
                              ),
                            ),
                          if (message.replyToBody != null)
                            Text(
                              message.replyToBody!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: secondaryText,
                                height: 1.35,
                              ),
                            ),
                        ],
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
            if (message.document != null)
              _DocumentMessageCard(document: message.document!),
            if (message.body != null && message.body!.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(
                  top: message.media != null || message.document != null
                      ? 7
                      : 0,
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
              // `widthFactor` : sans lui, l'Align s'étire jusqu'à la largeur
              // maximale de la bulle et laisse un grand vide à droite des
              // médias ou des messages courts.
              widthFactor: 1,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (message.body != null && message.body!.isNotEmpty)
                    TtsIconButton(
                      text: message.body!,
                      tooltip: AppLocalizations.of(context)!.chatListen,
                      color: secondaryText,
                    ),
                  if (message.isMine)
                    IconButton(
                      tooltip: 'Modifier ou supprimer',
                      onPressed: onLongPress,
                      visualDensity: VisualDensity.compact,
                      iconSize: 16,
                      color: secondaryText,
                      icon: const Icon(Icons.more_horiz_rounded),
                    ),
                  Text(
                    '${message.editedAt != null ? 'modifié · ' : ''}$stamp',
                    style: TextStyle(fontSize: 10, color: secondaryText),
                  ),
                ],
              ),
            ),
            if (message.reactions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 7),
                child: Align(
                  alignment: isMine
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  widthFactor: 1,
                  child: Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      for (final r in message.reactions)
                        GestureDetector(
                          onTap: () => onReact(r.emoji),
                          child: TweenAnimationBuilder<double>(
                            key: ValueKey('${r.emoji}-${r.count}-${r.mine}'),
                            tween: Tween(
                              begin: r.mine ? 0.82 : 0.94,
                              end: 1,
                            ),
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutBack,
                            builder: (context, scale, child) =>
                                Transform.scale(scale: scale, child: child),
                            child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: r.mine
                                  ? (darkBubble
                                        ? Colors.white.withValues(alpha: 0.18)
                                        : colors.primaryContainer)
                                  : (darkBubble
                                        ? Colors.white.withValues(alpha: 0.08)
                                        : colors.surfaceContainerLow),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: r.mine
                                    ? colors.primary.withValues(alpha: 0.45)
                                    : colors.outlineVariant.withValues(
                                        alpha: 0.45,
                                      ),
                              ),
                            ),
                            child: Text(
                              '${r.emoji}${r.count > 1 ? ' ${r.count}' : ''}',
                              style: TextStyle(
                                fontSize: 11.5,
                                height: 1.2,
                                color: darkBubble
                                    ? AppColors.ivoryStrong
                                    : colors.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (isMine) {
      return Align(
        alignment: Alignment.centerRight,
        child: Semantics(
          label: 'Message de ${message.authorName}',
          child: bubble,
        ),
      );
    }

    final seed = message.authorName.runes.fold<int>(
      0,
      (sum, rune) => sum + rune,
    );

    return Semantics(
      label: 'Message de ${message.authorName}',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 36,
            child: firstInGroup
                ? Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: UserAvatar(
                      name: message.authorName,
                      imageUrl: message.authorAvatarUrl,
                      size: 32,
                      seed: seed,
                      circular: true,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 8),
          Flexible(child: bubble),
        ],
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
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        colors.outlineVariant.withValues(alpha: 0),
                        colors.outlineVariant.withValues(alpha: 0.7),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: colors.outlineVariant.withValues(alpha: 0.6),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 11,
                      color: colors.secondary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _label,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        colors.outlineVariant.withValues(alpha: 0.7),
                        colors.outlineVariant.withValues(alpha: 0),
                      ],
                    ),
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

class _JumpToLatest extends StatelessWidget {
  const _JumpToLatest({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerLowest,
      elevation: 4,
      shadowColor: colors.shadow.withValues(alpha: 0.2),
      shape: StadiumBorder(
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 9, 14, 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.south_rounded, size: 16, color: colors.secondary),
              const SizedBox(width: 6),
              Text(
                AppLocalizations.of(context)!.chatLastMessages,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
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
    final preview = _messagePreview(message);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.65),
            ),
            boxShadow: [
              BoxShadow(
                color: colors.shadow.withValues(alpha: 0.05),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 3,
                height: 34,
                decoration: BoxDecoration(
                  color: colors.secondary,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(width: 10),
              Icon(Icons.reply_rounded, size: 16, color: colors.secondary),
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
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: AppLocalizations.of(context)!.chatCancelReply,
                icon: const Icon(Icons.close_rounded, size: 18),
                onPressed: onClose,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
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
      icon: LivelyIcon(icon: icon, size: 20),
      style: IconButton.styleFrom(
        backgroundColor: colors.surfaceContainerLow,
        foregroundColor: colors.onSurfaceVariant,
        disabledBackgroundColor: colors.surfaceContainerLow.withValues(
          alpha: 0.5,
        ),
        disabledForegroundColor: colors.onSurfaceVariant.withValues(alpha: 0.4),
        minimumSize: const Size(44, 44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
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

/// Tuile sobre pour un fichier joint (audio, vidéo illisible, document).
///
/// Fond neutre et bord discret : elle s'intègre dans la bulle sans créer
/// de bloc de couleur trop visible.
class _FileTile extends StatelessWidget {
  const _FileTile({
    required this.icon,
    required this.fileName,
    required this.downloadTooltip,
    required this.onDownload,
    this.onOpen,
    this.openTooltip = 'Agrandir',
  });

  final IconData icon;
  final String fileName;
  final String downloadTooltip;
  final VoidCallback onDownload;
  final VoidCallback? onOpen;
  final String openTooltip;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onOpen ?? onDownload,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: colors.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: colors.primary),
            const SizedBox(width: 9),
            Flexible(
              child: Text(
                fileName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  color: colors.onSurface,
                ),
              ),
            ),
            if (onOpen != null)
              IconButton(
                tooltip: openTooltip,
                icon: const Icon(Icons.zoom_in_rounded, size: 18),
                color: colors.primary,
                visualDensity: VisualDensity.compact,
                onPressed: onOpen,
              ),
            IconButton(
              tooltip: downloadTooltip,
              icon: const Icon(Icons.download_rounded, size: 18),
              color: colors.primary,
              visualDensity: VisualDensity.compact,
              onPressed: onDownload,
            ),
          ],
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
    return Stack(
      children: [
        _AdaptiveImage(
          url: media.signedUrl,
          semanticsLabel: AppLocalizations.of(context)!.chatOpenPhoto,
          maxWidth: 300,
          maxHeight: 340,
          onTap: () => _openZoom(context),
          placeholder: Container(
            width: 230,
            height: 150,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(child: CircularProgressIndicator()),
          ),
          errorWidget: _fileTile(context),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MediaOverlayButton(
                tooltip: 'Agrandir la photo',
                icon: Icons.zoom_in_rounded,
                onTap: () => _openZoom(context),
              ),
              const SizedBox(width: 6),
              _MediaOverlayButton(
                tooltip: AppLocalizations.of(context)!.chatDownloadPhoto,
                icon: Icons.download_rounded,
                onTap: onDownload,
              ),
            ],
          ),
        ),
      ],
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
                    tooltip: AppLocalizations.of(context)!.chatDownloadPhoto,
                    icon: const Icon(Icons.download),
                    onPressed: () {
                      onDownload();
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: 'Fermer la photo',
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
    return _FileTile(
      icon: icon,
      fileName: media.fileName,
      openTooltip: 'Agrandir le document',
      onOpen: () => _openFileDialog(context),
      downloadTooltip: 'Télécharger le document',
      onDownload: onDownload,
    );
  }

  /// Modale « document » : aperçu quand c'est possible (image, texte),
  /// sinon fiche descriptive — avec ouverture navigateur et téléchargement.
  void _openFileDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560, maxHeight: 640),
          child: _DocumentViewer(
            media: media,
            onDownload: () {
              Navigator.pop(dialogContext);
              onDownload();
            },
          ),
        ),
      ),
    );
  }
}

/// Carte d'un document familial partagé dans le chat (décision D-41).
///
/// Le titre est celui du document au moment du chargement : la carte
/// référence la ligne `documents`, donc un renommage ou une modification du
/// contenu se reflète au prochain rafraîchissement. Taper ouvre l'aperçu
/// en modale, sans quitter la discussion.
class _DocumentMessageCard extends ConsumerWidget {
  const _DocumentMessageCard({required this.document});

  final MessageDocument document;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showDocumentPreviewById(
          context,
          document.id,
          onEdit: () => showDocumentEditor(
            context,
            ref,
            circleId: document.circleId,
            documentId: document.id,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.description_outlined,
                size: 20,
                color: colors.primary,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      document.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: colors.onSurface,
                      ),
                    ),
                    Text(
                      'Document du cercle · toucher pour prévisualiser',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.open_in_new_rounded,
                size: 16,
                color: colors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Contenu de la modale document : en-tête (nom + actions en haut à
/// droite, comme les autres médias), corps avec aperçu ou fiche.
class _DocumentViewer extends ConsumerStatefulWidget {
  const _DocumentViewer({required this.media, required this.onDownload});

  final MessageMedia media;
  final VoidCallback onDownload;

  @override
  ConsumerState<_DocumentViewer> createState() => _DocumentViewerState();
}

class _DocumentViewerState extends ConsumerState<_DocumentViewer> {
  String? _textPreview;
  bool _loadingText = false;
  bool _textFailed = false;

  bool get _isImage => widget.media.kind == 'image';
  bool get _isPdf {
    final mime = widget.media.mimeType.toLowerCase();
    return mime == 'application/pdf' ||
        widget.media.fileName.toLowerCase().endsWith('.pdf');
  }
  bool get _isText {
    final mime = widget.media.mimeType.toLowerCase();
    final name = widget.media.fileName.toLowerCase();
    return mime.startsWith('text/') ||
        mime == 'application/json' ||
        name.endsWith('.txt') ||
        name.endsWith('.md') ||
        name.endsWith('.csv') ||
        name.endsWith('.json');
  }

  IconData get _icon => switch (widget.media.kind) {
    'video' => Icons.videocam_outlined,
    'audio' => Icons.audio_file_outlined,
    'image' => Icons.image_outlined,
    _ => Icons.insert_drive_file_outlined,
  };

  @override
  void initState() {
    super.initState();
    if (_isText) _loadText();
  }

  Future<void> _loadText() async {
    setState(() {
      _loadingText = true;
      _textFailed = false;
    });
    try {
      final response = await http.get(Uri.parse(widget.media.signedUrl));
      if (response.statusCode == 200) {
        // Coupe les très longs fichiers pour rester fluide.
        var body = utf8.decode(response.bodyBytes, allowMalformed: true);
        if (body.length > 20000) body = '${body.substring(0, 20000)}\n…';
        if (mounted) setState(() => _textPreview = body);
      } else {
        if (mounted) setState(() => _textFailed = true);
      }
    } catch (_) {
      if (mounted) setState(() => _textFailed = true);
    } finally {
      if (mounted) setState(() => _loadingText = false);
    }
  }

  /// Extrait le texte du PDF côté Edge Function, puis Kokoro le lit.
  Future<String> _loadPdfText() async {
    final response = await http.get(Uri.parse(widget.media.signedUrl));
    if (response.statusCode != 200) {
      throw StateError('Téléchargement du PDF impossible.');
    }
    return ref.read(aiRepositoryProvider).extractText(
          bytes: response.bodyBytes,
          filename: widget.media.fileName,
          mime: widget.media.mimeType,
        );
  }

  Future<void> _openExternal() async {
    try {
      await launchUrl(
        Uri.parse(widget.media.signedUrl),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      if (mounted) widget.onDownload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // En-tête : nom du fichier à gauche, actions à droite.
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 6),
          child: Row(
            children: [
              Icon(_icon, size: 22, color: colors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.media.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              if (_textPreview != null)
                TtsButton(
                  text: _textPreview!,
                  label: 'Écouter',
                )
              else if (_isPdf)
                TtsButton(
                  textLoader: _loadPdfText,
                  label: 'Écouter',
                ),
              IconButton(
                tooltip: AppLocalizations.of(context)!.chatDownloadDocument,
                icon: const Icon(Icons.download_rounded),
                onPressed: widget.onDownload,
              ),
              IconButton(
                tooltip: 'Fermer',
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        // Corps : aperçu ou fiche. `Flexible` est sûr ici car la modale
        // fournit une hauteur maximale bornée ; il évite le débordement
        // sur les petits écrans (sinon la modale dépasse et affiche
        // des rayures jaunes au lieu de rester lisible).
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 430),
            child: _isImage
                ? InteractiveViewer(
                    maxScale: 6,
                    child: Center(
                      child: Image.network(
                        widget.media.signedUrl,
                        fit: BoxFit.contain,
                      ),
                    ),
                  )
                : _isText
                    ? _buildTextPreview(colors)
                    : _buildFallback(colors),
          ),
        ),
        // Pied : ouvrir dans le navigateur.
        if (!_isImage)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.media.mimeType,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: _openExternal,
                  style: FilledButton.styleFrom(
                    // Bouton compact dans une Row : hauteur fixée, largeur
                    // libre (le thème ne force plus le pleine largeur).
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: const Text('Ouvrir'),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildTextPreview(ColorScheme colors) {
    if (_loadingText) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_textFailed || _textPreview == null) {
      return Center(
        child: Text(
          'Aperçu indisponible — ouvrez le fichier pour le lire.',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        ),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Align(
        alignment: Alignment.topLeft,
        child: Text(
          _textPreview!,
          style: const TextStyle(fontSize: 13, height: 1.5),
        ),
      ),
    );
  }

  Widget _buildFallback(ColorScheme colors) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_icon, size: 56, color: colors.primary.withValues(alpha: 0.7)),
            const SizedBox(height: 14),
            Text(
              'Aucun aperçu pour ce type de fichier.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 4),
            Text(
              'Utilisez « Ouvrir » pour le consulter dans votre navigateur.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Bouton circulaire semi-transparent posé sur un média (zoom, plein écran).
class _MediaOverlayButton extends StatelessWidget {
  const _MediaOverlayButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black54,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, size: 18, color: Colors.white),
        ),
      ),
    );
  }
}

/// Image de message dimensionnée selon les proportions réelles du
/// média : plus de cadre fixe qui rogne ou laisse des bandes vides.
class _AdaptiveImage extends StatefulWidget {
  const _AdaptiveImage({
    required this.url,
    required this.semanticsLabel,
    required this.maxWidth,
    required this.maxHeight,
    required this.onTap,
    required this.placeholder,
    required this.errorWidget,
  });

  final String url;
  final String semanticsLabel;
  final double maxWidth;
  final double maxHeight;
  final VoidCallback onTap;
  final Widget placeholder;
  final Widget errorWidget;

  @override
  State<_AdaptiveImage> createState() => _AdaptiveImageState();
}

class _AdaptiveImageState extends State<_AdaptiveImage> {
  Size? _intrinsic;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  void _resolve() {
    final stream = NetworkImage(widget.url).resolve(
      const ImageConfiguration(),
    );
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        if (!mounted) return;
        setState(
          () => _intrinsic = Size(
            info.image.width.toDouble(),
            info.image.height.toDouble(),
          ),
        );
        stream.removeListener(listener);
      },
      onError: (_, _) {
        stream.removeListener(listener);
        if (mounted) setState(() => _failed = true);
      },
    );
    stream.addListener(listener);
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) return widget.errorWidget;
    final intrinsic = _intrinsic;
    if (intrinsic == null) return widget.placeholder;

    // Échelle pour tenir dans la boîte max sans déformer ; les petites
    // images ne sont pas agrandies au-delà de leur taille native.
    final scale = math.min(
      math.min(widget.maxWidth / intrinsic.width, widget.maxHeight / intrinsic.height),
      1.0,
    );
    final width = intrinsic.width * scale;
    final height = intrinsic.height * scale;

    return Semantics(
      label: widget.semanticsLabel,
      button: true,
      image: true,
      child: GestureDetector(
        onTap: widget.onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            widget.url,
            width: width,
            height: height,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => widget.errorWidget,
          ),
        ),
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
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: _buildTile(context),
      ),
    );
  }

  Widget _buildTile(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final progress = _duration.inMilliseconds > 0
        ? _position.inMilliseconds / _duration.inMilliseconds
        : 0.0;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 7, 4, 8),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.5),
        ),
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
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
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
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 12.5,
                        color: colors.onSurface,
                      ),
                    ),
                    Text(
                      '${_fmt(_position)} / ${_fmt(_duration)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: AppLocalizations.of(context)!.chatDownloadAudio,
                icon: const Icon(Icons.download_rounded, size: 18),
                color: colors.primary,
                visualDensity: VisualDensity.compact,
                onPressed: widget.onDownload,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 4,
                backgroundColor: colors.outlineVariant,
                valueColor: AlwaysStoppedAnimation(colors.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallbackTile(BuildContext context) {
    return _FileTile(
      icon: Icons.audio_file_outlined,
      fileName: widget.media.fileName,
      downloadTooltip: 'Télécharger l’audio',
      onDownload: widget.onDownload,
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
      } else {
        // L'écran a été quitté pendant l'initialisation : libérer le
        // contrôleur local, sinon la vidéo continue en arrière-plan.
        controller.dispose();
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

  /// Ouvre la vidéo dans une modale plein écran (son propre contrôleur,
  /// indépendant du lecteur intégré à la bulle).
  void _openFullscreen(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: _FullscreenVideoPlayer(
          url: widget.media.signedUrl,
          fileName: widget.media.fileName,
          onDownload: widget.onDownload,
        ),
      ),
    );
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
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    return Container(
      width: 240,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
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
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: AppLocalizations.of(context)!.chatFullscreenVideo,
                  icon: const Icon(
                    Icons.fullscreen_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                  onPressed: () => _openFullscreen(context),
                ),
                IconButton(
                  tooltip: AppLocalizations.of(context)!.chatDownloadVideo,
                  icon: const Icon(Icons.download, size: 18, color: Colors.white),
                  onPressed: widget.onDownload,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallbackTile(BuildContext context) {
    return _FileTile(
      icon: Icons.videocam_outlined,
      fileName: widget.media.fileName,
      downloadTooltip: 'Télécharger la vidéo',
      onDownload: widget.onDownload,
    );
  }
}

/// Lecteur vidéo dédié à la modale plein écran : contrôleur propre,
/// fermeture avec retour au chat, téléchargement possible.
class _FullscreenVideoPlayer extends StatefulWidget {
  const _FullscreenVideoPlayer({
    required this.url,
    required this.fileName,
    required this.onDownload,
  });

  final String url;
  final String fileName;
  final VoidCallback onDownload;

  @override
  State<_FullscreenVideoPlayer> createState() =>
      _FullscreenVideoPlayerState();
}

class _FullscreenVideoPlayerState extends State<_FullscreenVideoPlayer> {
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
      final controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
      await controller.initialize();
      controller.setLooping(false);
      await controller.play();
      if (mounted) {
        setState(() {
          _controller = controller;
          _ready = true;
        });
      } else {
        // L'écran a été quitté pendant l'initialisation : libérer le
        // contrôleur local, sinon la vidéo continue en arrière-plan.
        controller.dispose();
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
    return Stack(
      children: [
        Center(
          child: _failed
              ? const Icon(Icons.broken_image_outlined,
                  color: Colors.white54, size: 64)
              : !_ready || controller == null
                  ? const CircularProgressIndicator()
                  : AspectRatio(
                      aspectRatio: controller.value.aspectRatio,
                      child: VideoPlayer(controller),
                    ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: AppLocalizations.of(context)!.chatDownloadVideo,
                    icon: const Icon(Icons.download),
                    onPressed: () {
                      widget.onDownload();
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: AppLocalizations.of(context)!.chatCloseVideo,
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_ready && controller != null)
          Positioned(
            bottom: 24,
            left: 0,
            right: 0,
            child: Center(
              child: IconButton.filled(
                iconSize: 40,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                  foregroundColor: Colors.white,
                ),
                icon: Icon(
                  controller.value.isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                ),
                onPressed: _toggle,
              ),
            ),
          ),
      ],
    );
  }
}

/// Bouton « Charger les messages précédents » en haut du fil.
class _LoadOlderTile extends StatelessWidget {
  const _LoadOlderTile({required this.loading, required this.onTap});

  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Material(
          color: colors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(999),
          child: InkWell(
            onTap: loading ? null : onTap,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: colors.outlineVariant.withValues(alpha: 0.65),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (loading)
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.secondary,
                      ),
                    )
                  else
                    Icon(
                      Icons.history_rounded,
                      size: 15,
                      color: colors.secondary,
                    ),
                  const SizedBox(width: 7),
                  Text(
                    loading
                        ? 'Chargement…'
                        : 'Messages précédents',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pastille de filtre de recherche dans le fil.
class _SearchChip extends StatelessWidget {
  const _SearchChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: appMotion(context, const Duration(milliseconds: 160)),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? colors.primary : colors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? colors.primary
                : colors.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: selected ? colors.onPrimary : colors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Barre de filtres affichée pendant la recherche dans le fil :
/// période, type de contenu et auteur.
class _SearchFiltersBar extends StatelessWidget {
  const _SearchFiltersBar({
    required this.results,
    required this.typeFilter,
    required this.authorFilter,
    required this.periodFilter,
    required this.onTypeChanged,
    required this.onAuthorChanged,
    required this.onPeriodChanged,
  });

  final List<ChatMessage> results;
  final String typeFilter;
  final String? authorFilter;
  final String periodFilter;
  final ValueChanged<String> onTypeChanged;
  final ValueChanged<String?> onAuthorChanged;
  final ValueChanged<String> onPeriodChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    // Auteurs distincts présents dans les résultats.
    final authors = <String, String>{};
    for (final m in results) {
      authors.putIfAbsent(m.authorId, () => m.authorName);
    }
    final authorEntries = authors.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    Widget separator() => Container(
      width: 1,
      height: 18,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      color: colors.outlineVariant.withValues(alpha: 0.7),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          bottom: BorderSide(
            color: colors.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _FilterGroupLabel(label: AppLocalizations.of(context)!.chatPeriod),
            _SearchChip(
              label: AppLocalizations.of(context)!.chatFilterAll,
              selected: periodFilter == 'all',
              onTap: () => onPeriodChanged('all'),
            ),
            _SearchChip(
              label: "Aujourd'hui",
              selected: periodFilter == 'today',
              onTap: () => onPeriodChanged('today'),
            ),
            _SearchChip(
              label: '7 jours',
              selected: periodFilter == 'week',
              onTap: () => onPeriodChanged('week'),
            ),
            separator(),
            _FilterGroupLabel(label: AppLocalizations.of(context)!.chatTypeLabel),
            _SearchChip(
              label: AppLocalizations.of(context)!.chatFilterAll,
              selected: typeFilter == 'all',
              onTap: () => onTypeChanged('all'),
            ),
            _SearchChip(
              label: AppLocalizations.of(context)!.chatFilterText,
              selected: typeFilter == 'text',
              onTap: () => onTypeChanged('text'),
            ),
            _SearchChip(
              label: AppLocalizations.of(context)!.chatFilterImages,
              selected: typeFilter == 'image',
              onTap: () => onTypeChanged('image'),
            ),
            _SearchChip(
              label: AppLocalizations.of(context)!.chatFilterVideos,
              selected: typeFilter == 'video',
              onTap: () => onTypeChanged('video'),
            ),
            _SearchChip(
              label: AppLocalizations.of(context)!.chatFilterAudio,
              selected: typeFilter == 'audio',
              onTap: () => onTypeChanged('audio'),
            ),
            _SearchChip(
              label: AppLocalizations.of(context)!.chatFilterFiles,
              selected: typeFilter == 'file',
              onTap: () => onTypeChanged('file'),
            ),
            if (authorEntries.length > 1) ...[
              separator(),
              _FilterGroupLabel(label: AppLocalizations.of(context)!.chatAuthorLabel),
              _SearchChip(
                label: AppLocalizations.of(context)!.chatFilterAll,
                selected: authorFilter == null,
                onTap: () => onAuthorChanged(null),
              ),
              for (final entry in authorEntries)
                _SearchChip(
                  label: entry.value,
                  selected: authorFilter == entry.key,
                  onTap: () => onAuthorChanged(
                    authorFilter == entry.key ? null : entry.key,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Barre de filtre par type de contenu, toujours visible dans le fil
/// quand on n'est pas en train de chercher.
class _ThreadTypeFilterBar extends StatelessWidget {
  const _ThreadTypeFilterBar({
    required this.typeFilter,
    required this.onTypeChanged,
  });

  final String typeFilter;
  final ValueChanged<String> onTypeChanged;

  List<(String, String)> _options(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return [
      ('all', l10n.chatFilterAll),
      ('text', l10n.chatFilterText),
      ('image', l10n.chatFilterImages),
      ('video', l10n.chatFilterVideos),
      ('audio', l10n.chatFilterAudio),
      ('file', l10n.chatFilterFiles),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final option in _options(context))
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _SearchChip(
                  label: option.$2,
                  selected: typeFilter == option.$1,
                  onTap: () => onTypeChanged(option.$1),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// État vide quand un filtre de type masque tous les messages.
class _EmptyMediaFilter extends StatelessWidget {
  const _EmptyMediaFilter({required this.typeFilter, required this.onReset});

  final String typeFilter;
  final VoidCallback onReset;

  static const _labels = {
    'text': 'texte',
    'image': 'images',
    'video': 'vidéos',
    'audio': 'audio',
    'file': 'fichiers',
  };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final label = _labels[typeFilter] ?? 'ce contenu';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.filter_alt_off_outlined,
              size: 48,
              color: colors.outlineVariant,
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.chatNoType(label),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: onReset,
              icon: const Icon(Icons.restart_alt_rounded, size: 18),
              label: Text(AppLocalizations.of(context)!.chatResetFilter),
            ),
          ],
        ),
      ),
    );
  }
}

/// Libellé de groupe de filtres dans la barre de recherche.
class _FilterGroupLabel extends StatelessWidget {
  const _FilterGroupLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.outline,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
