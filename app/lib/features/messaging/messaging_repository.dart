import 'dart:typed_data';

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
    required this.unreadCount,
  });

  final String id;
  final String kind; // 'circle' | 'direct'
  final String title; // nom du cercle, ou nom du pair (direct)
  final String peerName;
  final DateTime? lastMessageAt;
  final String lastMessagePreview;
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
  });

  final String id;
  final String kind; // 'image' | 'video' | 'audio' | 'file'
  final String mimeType;
  final String fileName;
  final String signedUrl;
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
    this.replyToBody,
    this.replyToAuthor,
    this.media,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String? body;
  final String kind;
  final DateTime createdAt;
  final bool isMine;
  final String? replyToBody;
  final String? replyToAuthor;
  final MessageMedia? media;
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
      final body = row['last_message_body'] as String?;
      final msgKind = row['last_message_kind'] as String?;
      return ConversationInfo(
        id: row['id'] as String,
        kind: kind,
        title: row['title'] as String? ?? 'Discussion',
        peerName: kind == 'direct' ? peerName : '',
        lastMessageAt: row['last_message_at'] == null
            ? null
            : DateTime.parse(row['last_message_at'] as String),
        lastMessagePreview: body ??
            (msgKind == 'media' ? 'A partagé un média' : 'Aucun message'),
        unreadCount: (row['unread_count'] as num?)?.toInt() ?? 0,
      );
    }).toList();
  }

  /// Salon de discussion d'un cercle (créé à la demande).
  Future<String> circleConversationId(String circleId) {
    return _client
        .rpc('get_or_create_circle_conversation', params: {'p_circle_id': circleId})
        .then((id) => id as String);
  }

  /// Ouvre (ou crée) une conversation directe avec un autre membre.
  Future<String> directConversationId(String userId) {
    return _client
        .rpc('get_or_create_direct_conversation', params: {'p_user_id': userId})
        .then((id) => id as String);
  }

  Future<void> markRead(String conversationId) {
    return _client.rpc('mark_conversation_read',
        params: {'p_conversation_id': conversationId});
  }

  // ---------- Messages ----------

  Future<List<ChatMessage>> fetchMessages(String conversationId) async {
    final rows = await _client
        .from('messages')
        .select('id, author_id, kind, body, media_asset_id, reply_to_id, '
            'created_at, profiles!messages_author_id_fkey(display_name), '
            'media:media_assets!messages_media_asset_id_fkey('
            'id, kind, mime_type, file_name, storage_path)')
        .eq('conversation_id', conversationId)
        .isFilter('deleted_at', null)
        .order('created_at', ascending: true);

    // Réponses citées : on récupère leur corps/auteur en une requête.
    final replyIds = rows
        .map((r) => r['reply_to_id'] as String?)
        .whereType<String>()
        .toSet()
        .toList();
    final replies = <String, Map<String, dynamic>>{};
    if (replyIds.isNotEmpty) {
      final replyRows = await _client
          .from('messages')
          .select('id, body, kind, profiles!messages_author_id_fkey(display_name)')
          .inFilter('id', replyIds);
      for (final r in replyRows) {
        replies[r['id'] as String] = r;
      }
    }

    final messages = <ChatMessage>[];
    for (final row in rows) {
      messages.add(await _mapMessage(row, replies));
    }
    return messages;
  }

  Future<ChatMessage> _mapMessage(
    Map<String, dynamic> row,
    Map<String, Map<String, dynamic>> replies,
  ) async {
    final authorId = row['author_id'] as String;
    final profile = row['profiles'] as Map<String, dynamic>?;
    final mediaRow = row['media'] as Map<String, dynamic>?;

    MessageMedia? media;
    if (mediaRow != null) {
      // URL signée de courte durée pour lire le fichier privé.
      final signed = await _client.storage
          .from('media')
          .createSignedUrl(mediaRow['storage_path'] as String, 3600);
      media = MessageMedia(
        id: mediaRow['id'] as String,
        kind: mediaRow['kind'] as String,
        mimeType: mediaRow['mime_type'] as String,
        fileName: mediaRow['file_name'] as String? ?? 'fichier',
        signedUrl: signed,
      );
    }

    final replyId = row['reply_to_id'] as String?;
    final reply = replyId == null ? null : replies[replyId];

    return ChatMessage(
      id: row['id'] as String,
      authorId: authorId,
      authorName: profile?['display_name'] as String? ?? 'Membre',
      body: row['body'] as String?,
      kind: row['kind'] as String,
      createdAt: DateTime.parse(row['created_at'] as String),
      isMine: authorId == _uid,
      replyToBody: reply?['body'] as String? ??
          (reply?['kind'] == 'media' ? 'A partagé un média' : null),
      replyToAuthor: (reply?['profiles'] as Map<String, dynamic>?)?['display_name']
          as String?,
      media: media,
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
      'body': mediaAssetId == null ? body.trim() : (body.trim().isEmpty ? null : body.trim()),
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

    await _client.storage.from('media').uploadBinary(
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

  /// Suppression douce d'un de ses messages.
  Future<void> deleteMessage(String messageId) {
    return _client
        .from('messages')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', messageId);
  }
}

final messagingRepositoryProvider = Provider<MessagingRepository>(
  (ref) => MessagingRepository(ref.watch(supabaseClientProvider)),
);
