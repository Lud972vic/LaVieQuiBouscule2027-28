/// Couche « données » du module messagerie : conversations et messages.
///
/// Comme [FamilyRepository], c'est le SEUL endroit où le module messaging
/// parle à Supabase. Les écrans (conversations, chat) passent par lui.
///
/// Modèle de données (côté Supabase) :
/// - `conversations` : un salon (de cercle ou direct) ;
/// - `messages` : un message texte ou média, avec `reply_to_id` pour les
///   citations et `deleted_at` pour la suppression douce ;
/// - `media_assets` : métadonnées d'un fichier ; le fichier lui-même est
///   dans le bucket Storage `media` (privé → URL signées) ;
/// - `message_reactions` : réactions emoji par utilisateur.
///
/// ⚠️ La plupart des lectures passent par des RPC (`my_conversations`,
/// `mark_conversation_read`, `get_or_create_*_conversation`) car la RLS
/// rend ces vues impossibles en requêtes directes. Les messages médias
/// sont servis par URL signées valables 1 h (voir `_mapMessage`).
///
/// ⚠️ Sensible : `_uid` suppose un utilisateur connecté ; la sécurité
/// réelle est dans les policies RLS, pas ici.
library;

import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers.dart';

/// Une discussion telle qu'affichée dans la liste.
class ConversationInfo {
  const ConversationInfo({
    required this.id,
    required this.kind,
    required this.title,
    required this.peerName,
    required this.lastMessageAt,
    required this.lastMessagePreview,
    required this.lastMessageAuthor,
    required this.lastMessageIsMedia,
    required this.unreadCount,
    this.circleId,
  });

  final String id;
  final String kind; // 'circle' | 'direct'
  final String? circleId; // renseigné pour les discussions de cercle
  final String title; // nom du cercle, ou nom du pair (direct)
  final String peerName;
  final DateTime? lastMessageAt;
  final String lastMessagePreview;
  final String? lastMessageAuthor;
  final bool lastMessageIsMedia;
  final int unreadCount;
}

/// Un média joint à un message.
class MessageMedia {
  const MessageMedia({
    required this.id,
    required this.kind,
    required this.mimeType,
    required this.fileName,
    required this.signedUrl,
    required this.storagePath,
  });

  final String id;
  final String kind; // 'image' | 'video' | 'audio' | 'file'
  final String mimeType;
  final String fileName;
  final String signedUrl;
  final String storagePath;
}

/// Un document familial partagé dans le chat.
///
/// Le message ne contient pas le texte : il référence la ligne `documents`
/// (titre vivant, contenu modifiable). Un clic ouvre l'éditeur du document.
class MessageDocument {
  const MessageDocument({
    required this.id,
    required this.circleId,
    required this.title,
  });

  final String id;
  final String circleId;
  final String title;
}

/// Réaction agrégée sur un message : emoji, nombre, et si j'y ai réagi.
class MessageReaction {
  const MessageReaction({
    required this.emoji,
    required this.count,
    required this.mine,
  });

  final String emoji;
  final int count;
  final bool mine;
}

/// Message affiché dans le fil.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.body,
    required this.kind,
    required this.createdAt,
    required this.isMine,
    this.authorAvatarUrl,
    this.replyToBody,
    this.replyToAuthor,
    this.media,
    this.document,
    this.editedAt,
    this.reactions = const [],
  });

  final String id;
  final String authorId;
  final String authorName;
  final String? authorAvatarUrl;
  final String? body;
  final String kind;
  final DateTime createdAt;
  final bool isMine;
  final String? replyToBody;
  final String? replyToAuthor;
  final MessageMedia? media;
  final MessageDocument? document;
  final DateTime? editedAt;
  final List<MessageReaction> reactions;
}

/// Une page de messages : les plus récents, avec l'indication
/// qu'il reste des messages plus anciens à charger.
class MessagePage {
  const MessagePage({required this.messages, required this.hasMore});

  final List<ChatMessage> messages;
  final bool hasMore;
}

/// Accès aux discussions : conversations, messages, médias.
class MessagingRepository {
  MessagingRepository(this._client);

  final SupabaseClient _client;

  SupabaseClient get client => _client;

  String get _uid => _client.auth.currentUser!.id;

  // ---------- Conversations ----------

  Future<List<ConversationInfo>> fetchConversations() async {
    final rows = await _client.rpc('my_conversations');
    return (rows as List).map((row) {
      final kind = row['kind'] as String;
      final peerName = row['peer_name'] as String? ?? '';
      final rawTitle = row['title'] as String?;
      final title = kind == 'direct' && peerName.isNotEmpty
          ? peerName
          : (rawTitle ?? 'Discussion');
      final body = row['last_message_body'] as String?;
      final msgKind = row['last_message_kind'] as String?;
      return ConversationInfo(
        id: row['id'] as String,
        kind: kind,
        title: title,
        peerName: kind == 'direct' ? peerName : '',
        lastMessageAt: row['last_message_at'] == null
            ? null
            : DateTime.parse(row['last_message_at'] as String),
        lastMessagePreview:
            body ??
            switch (msgKind) {
              'media' => 'A partagé un média',
              'document' => 'A partagé un document',
              _ => 'Aucun message',
            },
        lastMessageAuthor: row['last_message_author'] as String?,
        lastMessageIsMedia: row['last_message_kind'] == 'media',
        unreadCount: (row['unread_count'] as num?)?.toInt() ?? 0,
        circleId: row['circle_id'] as String?,
      );
    }).toList();
  }

  /// Tous les messages d'une conversation (pour l'export du cercle).
  /// Remonte l'historique page par page, du plus ancien au plus récent.
  Future<List<ChatMessage>> fetchAllMessages(String conversationId) async {
    final all = <ChatMessage>[];
    DateTime? before;
    while (true) {
      final page = await fetchMessages(
        conversationId,
        limit: 100,
        before: before,
      );
      if (page.messages.isEmpty) break;
      all.insertAll(0, page.messages);
      if (!page.hasMore) break;
      before = page.messages.first.createdAt;
    }
    return all;
  }

  /// Salon de discussion d'un cercle (créé à la demande).
  Future<String> circleConversationId(String circleId) {
    return _client
        .rpc(
          'get_or_create_circle_conversation',
          params: {'p_circle_id': circleId},
        )
        .then((id) => id as String);
  }

  /// Ouvre (ou crée) une conversation directe avec un autre membre.
  Future<String> directConversationId(String userId) {
    return _client
        .rpc('get_or_create_direct_conversation', params: {'p_user_id': userId})
        .then((id) => id as String);
  }

  /// Cercle auquel appartient une conversation de cercle, ou `null` pour
  /// une discussion privée. Sert au chat pour proposer la création d'un
  /// document familial (qui doit être rattaché à un cercle).
  Future<String?> circleIdForConversation(String conversationId) async {
    final row = await _client
        .from('conversations')
        .select('circle_id')
        .eq('id', conversationId)
        .maybeSingle();
    return row?['circle_id'] as String?;
  }

  Future<void> markRead(String conversationId) {
    return _client.rpc(
      'mark_conversation_read',
      params: {'p_conversation_id': conversationId},
    );
  }

  // ---------- Messages ----------

  /// Derniers messages du fil, paginés. On demande un message de plus
  /// que la page pour savoir s'il en reste d'autres avant.
  /// [before] permet de remonter dans l'historique : ne retourne que
  /// les messages strictement plus anciens que cette date.
  Future<MessagePage> fetchMessages(
    String conversationId, {
    int limit = 40,
    DateTime? before,
  }) async {
    var query = _client
        .from('messages')
        .select(_messageSelect)
        .eq('conversation_id', conversationId)
        .isFilter('deleted_at', null);
    if (before != null) {
      query = query.lt(
        'created_at',
        before.toUtc().toIso8601String(),
      );
    }
    final rawRows = await query
        .order('created_at', ascending: false)
        .limit(limit + 1);

    final hasMore = rawRows.length > limit;
    final rows = (hasMore ? rawRows.take(limit) : rawRows).toList().reversed
        .toList();

    return MessagePage(
      messages: await _mapRows(rows),
      hasMore: hasMore,
    );
  }

  /// Colonnes lues pour chaque message du fil.
  static const _messageSelect =
      'id, author_id, kind, body, media_asset_id, document_id, reply_to_id, '
      'created_at, edited_at, profiles!messages_author_id_fkey('
      'display_name, avatar_url), '
      'media:media_assets!messages_media_asset_id_fkey('
      'id, kind, mime_type, file_name, storage_path), '
      'document:documents!messages_document_id_fkey(id, circle_id, title)';

  /// Recherche dans le fil : corps des messages et noms de fichiers
  /// joints. Retourne les résultats du plus récent au plus ancien.
  Future<List<ChatMessage>> searchMessages(
    String conversationId,
    String query, {
    int limit = 60,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];
    final pattern = '%$trimmed%';

    // Les médias sont dans une table jointe : on récupère d'abord les
    // assets dont le nom correspond, puis les messages associés.
    final mediaRows = await _client
        .from('media_assets')
        .select('id')
        .ilike('file_name', pattern)
        .limit(100);
    final mediaIds = mediaRows
        .map((r) => r['id'] as String)
        .toList();

    // Deux requêtes fusionnées : corps du message et noms de fichiers.
    final textRows = await _client
        .from('messages')
        .select(_messageSelect)
        .eq('conversation_id', conversationId)
        .isFilter('deleted_at', null)
        .ilike('body', pattern)
        .order('created_at', ascending: false)
        .limit(limit);

    var mediaMessageRows = <Map<String, dynamic>>[];
    if (mediaIds.isNotEmpty) {
      mediaMessageRows = await _client
          .from('messages')
          .select(_messageSelect)
          .eq('conversation_id', conversationId)
          .isFilter('deleted_at', null)
          .inFilter('media_asset_id', mediaIds)
          .order('created_at', ascending: false)
          .limit(limit);
    }

    // Déduplique par id et trie du plus récent au plus ancien.
    final byId = <String, Map<String, dynamic>>{};
    for (final row in [...textRows, ...mediaMessageRows]) {
      byId[row['id'] as String] = row;
    }
    final sorted = byId.values.toList()
      ..sort(
        (a, b) => (b['created_at'] as String).compareTo(a['created_at'] as String),
      );
    final chronological = sorted.take(limit).toList().reversed.toList();
    return _mapRows(chronological);
  }

  /// Transforme des lignes brutes en messages affichables :
  /// réponses citées, réactions agrégées et URL signées des médias.
  ///
  /// ⚠️ Performance : les trois requêtes (réponses, réactions, URL signées)
  /// partent EN PARALLÈLE. Avant, chaque média attendait son URL signée
  /// l'une après l'autre, ce qui provoquait une entrée dans le chat lente
  /// et saccadée dès qu'une conversation contenait plusieurs médias.
  Future<List<ChatMessage>> _mapRows(
    List<Map<String, dynamic>> rows,
  ) async {
    final replyIds = rows
        .map((r) => r['reply_to_id'] as String?)
        .whereType<String>()
        .toSet()
        .toList();
    final messageIds = rows.map((r) => r['id'] as String).toList();
    final mediaPaths = rows
        .map((r) => r['media'] as Map<String, dynamic>?)
        .whereType<Map<String, dynamic>>()
        .map((m) => m['storage_path'] as String)
        .toSet()
        .toList();

    // Réponses citées : une requête.
    final repliesFuture = replyIds.isEmpty
        ? Future.value(<Map<String, dynamic>>[])
        : _client
              .from('messages')
              .select(
                'id, body, kind, '
                'profiles!messages_author_id_fkey(display_name)',
              )
              .inFilter('id', replyIds)
              .then((value) => (value as List).cast<Map<String, dynamic>>());

    // Réactions : une requête pour tous les messages du fil.
    final reactionsFuture = messageIds.isEmpty
        ? Future.value(<Map<String, dynamic>>[])
        : _client
              .from('message_reactions')
              .select('message_id, emoji, user_id')
              .inFilter('message_id', messageIds)
              .then((value) => (value as List).cast<Map<String, dynamic>>());

    // Médias : UNE requête d'URL signées pour toute la page.
    final signedUrlsFuture = mediaPaths.isEmpty
        ? Future.value(<String, String>{})
        : _client.storage
              .from('media')
              .createSignedUrlsResult(mediaPaths, 3600)
              .then((results) {
                final signed = <String, String>{};
                for (final result in results) {
                  if (result is SignedUrlSuccess) {
                    signed[result.path] = result.signedUrl;
                  }
                }
                return signed;
              })
              .catchError((Object error) {
                debugPrint('Signed URLs batch failed: $error');
                return <String, String>{};
              });

    final replyRows = await repliesFuture;
    final reactionRows = await reactionsFuture;
    final signedByPath = await signedUrlsFuture;

    final replies = <String, Map<String, dynamic>>{};
    for (final r in replyRows) {
      replies[r['id'] as String] = r;
    }

    final grouped = <String, Map<String, Map<String, dynamic>>>{};
    for (final r in reactionRows) {
      final mid = r['message_id'] as String;
      final emoji = r['emoji'] as String;
      grouped
          .putIfAbsent(mid, () => {})
          .putIfAbsent(emoji, () => {'count': 0, 'mine': false});
      final g = grouped[mid]![emoji]!;
      g['count'] = (g['count'] as int) + 1;
      if (r['user_id'] == _uid) g['mine'] = true;
    }
    final reactionsByMessage = <String, List<MessageReaction>>{};
    grouped.forEach((mid, emojis) {
      reactionsByMessage[mid] = emojis.entries
          .map(
            (e) => MessageReaction(
              emoji: e.key,
              count: e.value['count'] as int,
              mine: e.value['mine'] as bool,
            ),
          )
          .toList();
    });

    return rows
        .map(
          (row) => _mapMessage(
            row,
            replies,
            reactionsByMessage[row['id'] as String] ?? const [],
            signedByPath,
          ),
        )
        .toList();
  }

  ChatMessage _mapMessage(
    Map<String, dynamic> row,
    Map<String, Map<String, dynamic>> replies,
    List<MessageReaction> reactions,
    Map<String, String> signedByPath,
  ) {
    final authorId = row['author_id'] as String;
    final profile = row['profiles'] as Map<String, dynamic>?;
    final mediaRow = row['media'] as Map<String, dynamic>?;
    final documentRow = row['document'] as Map<String, dynamic>?;

    MessageMedia? media;
    if (mediaRow != null) {
      final path = mediaRow['storage_path'] as String;
      // URL signée de courte durée pour lire le fichier privé. Si la
      // signature a échoué, la tuile média affichera un repli téléchargeable.
      media = MessageMedia(
        id: mediaRow['id'] as String,
        kind: mediaRow['kind'] as String,
        mimeType: mediaRow['mime_type'] as String,
        fileName: mediaRow['file_name'] as String? ?? 'fichier',
        signedUrl: signedByPath[path] ?? '',
        storagePath: path,
      );
    }

    final replyId = row['reply_to_id'] as String?;
    final reply = replyId == null ? null : replies[replyId];
    final replyKind = reply?['kind'] as String?;

    return ChatMessage(
      id: row['id'] as String,
      authorId: authorId,
      authorName: profile?['display_name'] as String? ?? 'Membre',
      authorAvatarUrl: profile?['avatar_url'] as String?,
      body: row['body'] as String?,
      kind: row['kind'] as String,
      createdAt: DateTime.parse(row['created_at'] as String),
      isMine: authorId == _uid,
      replyToBody:
          reply?['body'] as String? ??
          (replyKind == 'media'
              ? 'A partagé un média'
              : replyKind == 'document'
                  ? 'A partagé un document'
                  : null),
      replyToAuthor:
          (reply?['profiles'] as Map<String, dynamic>?)?['display_name']
              as String?,
      media: media,
      document: documentRow == null
          ? null
          : MessageDocument(
              id: documentRow['id'] as String,
              circleId: documentRow['circle_id'] as String,
              title: (documentRow['title'] as String?) ?? 'Sans titre',
            ),
      editedAt: row['edited_at'] == null
          ? null
          : DateTime.parse(row['edited_at'] as String),
      reactions: reactions,
    );
  }

  /// Envoie un message texte (ou média si [mediaAssetId] fourni).
  Future<void> sendMessage({
    required String conversationId,
    required String body,
    String? mediaAssetId,
    String? replyToId,
  }) {
    return _client.from('messages').insert({
      'conversation_id': conversationId,
      'author_id': _uid,
      'kind': mediaAssetId == null ? 'text' : 'media',
      'body': mediaAssetId == null
          ? body.trim()
          : (body.trim().isEmpty ? null : body.trim()),
      'media_asset_id': mediaAssetId,
      'reply_to_id': replyToId,
    });
  }

  /// Upload d'un média puis insertion du message associé.
  /// Retourne après envoi du message.
  Future<void> sendMedia({
    required String conversationId,
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String kind = 'file',
    String? caption,
  }) async {
    final ext = fileName.contains('.') ? fileName.split('.').last : 'bin';
    final path = '$_uid/${DateTime.now().millisecondsSinceEpoch}-$ext';

    await _client.storage
        .from('media')
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: mimeType, upsert: false),
        );

    final asset = await _client
        .from('media_assets')
        .insert({
          'owner_id': _uid,
          'storage_path': path,
          'kind': kind,
          'mime_type': mimeType,
          'size_bytes': bytes.length,
          'file_name': fileName,
        })
        .select('id')
        .single();

    await sendMessage(
      conversationId: conversationId,
      body: caption ?? '',
      mediaAssetId: asset['id'] as String,
    );
  }

  /// Ajoute, remplace ou retire ma réaction sur un message.
  ///
  /// D-43 : un utilisateur n'a qu'**une seule** réaction par message.
  /// - même emoji que la réaction existante → on la retire ;
  /// - emoji différent → on remplace l'ancienne.
  ///
  /// Tout se joue dans la RPC `set_message_reaction` (une transaction) :
  /// pas de fenêtre où l'ancienne réaction et la nouvelle coexistent.
  Future<void> toggleReaction(String messageId, String emoji) {
    return _client.rpc(
      'set_message_reaction',
      params: {'p_message_id': messageId, 'p_emoji': emoji},
    );
  }

  /// Édition du corps d'un message (auteur uniquement, via RLS).
  Future<void> editMessage(String messageId, String body) {
    return _client
        .from('messages')
        .update({
          'body': body.trim(),
          'edited_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', messageId);
  }

  /// Suppression douce d'un de ses messages.
  /// Si le message porte un média, le fichier storage et l'asset
  /// sont aussi effacés (propriétaire uniquement, via RLS).
  Future<void> deleteMessage(ChatMessage message) async {
    await _client
        .from('messages')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', message.id);

    final media = message.media;
    if (media != null) {
      try {
        // On efface le fichier storage ; la ligne media_assets reste
        // (référencée par le message soft-deleté, FK sans cascade).
        await _client.storage.from('media').remove([media.storagePath]);
      } catch (_) {
        // Le message est déjà masqué ; un résidu storage n'est pas bloquant.
      }
    }
  }
}

/// Provider global du repository messaging (partagé par toute l'app :
/// liste des discussions, chats, et badges de non-lus dans AppShell).
final messagingRepositoryProvider = Provider<MessagingRepository>(
  (ref) => MessagingRepository(ref.watch(supabaseClientProvider)),
);
