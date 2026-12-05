/// « Mes mots pour demain » — messages différés (Phase 7, D-36).
///
/// Le contenu est chiffré **sur l'appareil** (XChaCha20-Poly1305) avant
/// d'être stocké dans `content_envelope`. La clé est gérée par la plateforme
/// via Supabase Vault : elle est récupérable sur un autre appareil, mais
/// **la plateforme peut techniquement déchiffrer** (D-50, pas d'E2E).
/// Les anciens messages AES-GCM restent lisibles.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'package:cryptography/cryptography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers.dart';

class LegacyCryptoService {
  LegacyCryptoService(this._client);

  final SupabaseClient _client;
  final _xchacha = Xchacha20.poly1305Aead();
  final _aesGcm = AesGcm.with256bits();
  Future<SecretKey>? _keyFuture;

  Future<SecretKey> _key() async {
    return _keyFuture ??= _fetchKey();
  }

  Future<SecretKey> _fetchKey() async {
    final value = await _client.rpc('get_legacy_key');
    return SecretKeyData(base64Decode(value as String));
  }

  Future<Map<String, dynamic>> encrypt(String text) async {
    final key = await (_keyFuture ??= _key());
    final nonce = _xchacha.newNonce();
    final box = await _xchacha.encrypt(
      utf8.encode(text),
      secretKey: key,
      nonce: nonce,
    );
    return {
      'v': 1,
      'alg': 'XChaCha20-Poly1305',
      'nonce': base64Encode(box.nonce),
      'cipher': base64Encode(box.cipherText),
      'mac': base64Encode(box.mac.bytes),
    };
  }



  Future<({Map<String, dynamic> envelope, Uint8List cipherBytes})> encryptFile(
    Uint8List bytes,
  ) async {
    final key = await (_keyFuture ??= _key());
    final nonce = _xchacha.newNonce();
    final box = await _xchacha.encrypt(bytes, secretKey: key, nonce: nonce);
    return (
      envelope: {
        'v': 1,
        'alg': 'XChaCha20-Poly1305',
        'nonce': base64Encode(box.nonce),
        'mac': base64Encode(box.mac.bytes),
      },
      cipherBytes: Uint8List.fromList(box.cipherText),
    );
  }

  Future<Uint8List?> decryptFile(
    Map<String, dynamic> envelope,
    Uint8List cipherBytes, {
    String? keyBase64,
  }) async {
    try {
      final key = keyBase64 != null
          ? SecretKeyData(base64Decode(keyBase64))
          : await (_keyFuture ??= _key());
      final box = SecretBox(
        cipherBytes,
        nonce: base64Decode(envelope['nonce'] as String),
        mac: Mac(base64Decode(envelope['mac'] as String)),
      );
      final clear = await _xchacha.decrypt(box, secretKey: key);
      return Uint8List.fromList(clear);
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>> encryptBytes(Uint8List bytes) async {
    final key = await (_keyFuture ??= _key());
    final nonce = _xchacha.newNonce();
    final box = await _xchacha.encrypt(
      bytes,
      secretKey: key,
      nonce: nonce,
    );
    return {
      'v': 1,
      'alg': 'XChaCha20-Poly1305',
      'nonce': base64Encode(box.nonce),
      'cipher': base64Encode(box.cipherText),
      'mac': base64Encode(box.mac.bytes),
    };
  }

  /// Chiffre des octets avec une clé explicite (kit de continuité).
  Future<Map<String, dynamic>> encryptBytesWithKey(
    Uint8List bytes,
    String keyBase64,
  ) async {
    final key = SecretKeyData(base64Decode(keyBase64));
    final nonce = _xchacha.newNonce();
    final box = await _xchacha.encrypt(
      bytes,
      secretKey: key,
      nonce: nonce,
    );
    return {
      'v': 1,
      'alg': 'XChaCha20-Poly1305',
      'nonce': base64Encode(box.nonce),
      'cipher': base64Encode(box.cipherText),
      'mac': base64Encode(box.mac.bytes),
    };
  }

  Future<Uint8List?> decryptBytes(
    Map<String, dynamic> envelope, {
    String? keyBase64,
  }) async {
    try {
      final key = keyBase64 != null
          ? SecretKeyData(base64Decode(keyBase64))
          : await (_keyFuture ??= _key());
      final box = SecretBox(
        base64Decode(envelope['cipher'] as String),
        nonce: base64Decode(envelope['nonce'] as String),
        mac: Mac(base64Decode(envelope['mac'] as String)),
      );
      final algorithm = envelope['alg'] == 'AES-GCM' ? _aesGcm : _xchacha;
      final clear = await algorithm.decrypt(box, secretKey: key);
      return Uint8List.fromList(clear);
    } catch (_) {
      return null;
    }
  }

  Future<String?> decrypt(
    Map<String, dynamic> envelope, {
    String? keyBase64,
  }) async {
    try {
      final key = keyBase64 != null
          ? SecretKeyData(base64Decode(keyBase64))
          : await (_keyFuture ??= _key());
      final box = SecretBox(
        base64Decode(envelope['cipher'] as String),
        nonce: base64Decode(envelope['nonce'] as String),
        mac: Mac(base64Decode(envelope['mac'] as String)),
      );
      final algorithm = envelope['alg'] == 'AES-GCM'
          ? _aesGcm
          : _xchacha;
      final clear = await algorithm.decrypt(box, secretKey: key);
      return utf8.decode(clear);
    } catch (_) {
      return null;
    }
  }
}

final legacyCryptoProvider = Provider<LegacyCryptoService>(
  (ref) => LegacyCryptoService(ref.watch(supabaseClientProvider)),
);

class LegacyRecipientOption {
  const LegacyRecipientOption({
    required this.userId,
    required this.name,
    required this.circleName,
    this.avatarUrl,
  });

  final String userId;
  final String name;
  final String circleName;
  final String? avatarUrl;
}

class LegacyMessageInfo {
  const LegacyMessageInfo({
    required this.id,
    required this.title,
    required this.status,
    required this.deliveryMode,
    required this.deliveryDate,
    required this.createdAt,
    required this.contentEnvelope,
    required this.recipients,
  });

  final String id;
  final String title;
  final String status;
  final String deliveryMode;
  final DateTime deliveryDate;
  final DateTime createdAt;
  final Map<String, dynamic>? contentEnvelope;
  final List<String> recipients;
}


class LegacyDeathCase {
  const LegacyDeathCase({
    required this.caseId,
    required this.messageId,
    required this.reportedAt,
    required this.graceEndsAt,
    required this.reporterName,
  });

  final String caseId;
  final String messageId;
  final DateTime reportedAt;
  final DateTime graceEndsAt;
  final String? reporterName;
}

class LegacyReceivedMessage {
  const LegacyReceivedMessage({
    required this.id,
    required this.title,
    required this.authorName,
    required this.deliveryDate,
    required this.createdAt,
    required this.contentEnvelope,
  });

  final String id;
  final String title;
  final String authorName;
  final DateTime deliveryDate;
  final DateTime createdAt;
  final Map<String, dynamic>? contentEnvelope;
}

class LegacyReceivedAttachment {
  const LegacyReceivedAttachment({
    required this.id,
    required this.fileName,
    required this.mimeType,
    required this.kind,
    required this.storagePath,
    required this.envelope,
  });

  final String id;
  final String fileName;
  final String mimeType;
  final String kind;
  final String storagePath;
  final Map<String, dynamic> envelope;
}

class LegacyAttachment {
  const LegacyAttachment({
    required this.id,
    required this.messageId,
    required this.fileName,
    required this.mimeType,
    required this.kind,
    required this.sizeBytes,
    required this.storagePath,
    required this.envelope,
  });

  final String id;
  final String messageId;
  final String fileName;
  final String mimeType;
  final String kind;
  final int sizeBytes;
  final String storagePath;
  final Map<String, dynamic> envelope;
}

class LegacyMessagesRepository {
  LegacyMessagesRepository(this._client);

  final SupabaseClient _client;

  String get _uid => _client.auth.currentUser!.id;

  Future<List<LegacyMessageInfo>> fetchMine() async {
    final rows = await _client
        .from('legacy_messages')
        .select(
          'id, title, status, delivery_mode, delivery_date, created_at, '
          'content_envelope, '
          'legacy_recipients(user_id, external_email, external_name, '
          'profiles(display_name))',
        )
        .eq('author_id', _uid)
        .order('created_at', ascending: false);
    return (rows as List).map((raw) {
      final row = raw as Map<String, dynamic>;
      final recipients = (row['legacy_recipients'] as List? ?? const [])
          .map((entry) {
            final recipient = entry as Map<String, dynamic>;
            final profile = recipient['profiles'] as Map<String, dynamic>?;
            return profile?['display_name'] as String? ??
                recipient['external_name'] as String? ??
                recipient['external_email'] as String? ??
                'Destinataire';
          })
          .toList();
      return LegacyMessageInfo(
        id: row['id'] as String,
        title: row['title'] as String? ?? 'Sans titre',
        status: row['status'] as String? ?? 'draft',
        deliveryMode: row['delivery_mode'] as String? ?? 'scheduled',
        deliveryDate: DateTime.parse(row['delivery_date'] as String),
        createdAt: DateTime.parse(row['created_at'] as String),
        contentEnvelope: row['content_envelope'] as Map<String, dynamic>?,
        recipients: recipients,
      );
    }).toList();
  }

  /// Messages libérés dont l'utilisateur est destinataire.
  Future<List<LegacyReceivedMessage>> fetchReceived() async {
    final rows = await _client
        .from('legacy_messages')
        .select(
          'id, title, delivery_date, created_at, content_envelope, '
          'profiles(display_name), legacy_recipients!inner(user_id)',
        )
        .eq('legacy_recipients.user_id', _uid)
        .eq('status', 'released')
        .order('delivery_date', ascending: false);
    return (rows as List).map((raw) {
      final row = raw as Map<String, dynamic>;
      final profile = row['profiles'] as Map<String, dynamic>?;
      return LegacyReceivedMessage(
        id: row['id'] as String,
        title: row['title'] as String? ?? 'Sans titre',
        authorName: profile?['display_name'] as String? ?? 'Un proche',
        deliveryDate: DateTime.parse(row['delivery_date'] as String),
        createdAt: DateTime.parse(row['created_at'] as String),
        contentEnvelope: row['content_envelope'] as Map<String, dynamic>?,
      );
    }).toList();
  }

  /// Marque l'utilisateur comme actif (remise à zéro des rappels 30/60/90).
  Future<void> touchActivity() async {
    await _client.rpc('touch_legacy_activity');
  }

  /// Clé courante des messages différés, pour générer les parts du kit.
  Future<String> fetchLegacyKey() async {
    final data = await _client.rpc('get_legacy_key');
    return data as String;
  }

  /// Dossier de décès en cours de grâce pour l'utilisateur connecté.
  Future<LegacyDeathCase?> fetchMyDeathCase() async {
    final data = await _client.rpc('my_legacy_death_case');
    if (data == null) return null;
    final row = (data as Map).cast<String, dynamic>();
    return LegacyDeathCase(
      caseId: row['case_id'] as String,
      messageId: row['message_id'] as String,
      reportedAt: DateTime.parse(row['reported_at'] as String),
      graceEndsAt: DateTime.parse(row['grace_ends_at'] as String),
      reporterName: row['reporter_name'] as String?,
    );
  }

  /// Annule tous les dossiers de décès en grâce (« Je suis en vie »).
  Future<int> confirmAlive() async {
    final data = await _client.rpc(
      'confirm_legacy_alive',
      params: {'p_owner_id': _uid},
    );
    return (data as num?)?.toInt() ?? 0;
  }

  Future<Map<String, dynamic>> fetchReceivedContent(String messageId) async {
    final data = await _client.rpc(
      'get_released_legacy_message',
      params: {'p_id': messageId},
    );
    return (data as Map).cast<String, dynamic>();
  }

  Future<String?> fetchReceivedKey(String messageId) async {
    final data = await _client.rpc(
      'get_released_legacy_key',
      params: {'p_id': messageId},
    );
    return data as String?;
  }

  /// Membres des cercles de l'utilisateur, pour choisir les destinataires.
  Future<List<LegacyRecipientOption>> fetchRecipientOptions() async {
    final rows = await _client
        .from('circle_members')
        .select(
          'user_id, profiles(display_name, avatar_url), circles(name)',
        );
    final seen = <String>{};
    final options = <LegacyRecipientOption>[];
    for (final raw in rows) {
      final row = raw;
      final userId = row['user_id'] as String;
      if (userId == _uid || !seen.add(userId)) continue;
      final profile = row['profiles'] as Map<String, dynamic>?;
      final circle = row['circles'] as Map<String, dynamic>?;
      options.add(
        LegacyRecipientOption(
          userId: userId,
          name: profile?['display_name'] as String? ?? 'Membre',
          avatarUrl: profile?['avatar_url'] as String?,
          circleName: circle?['name'] as String? ?? 'Cercle',
        ),
      );
    }
    options.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return options;
  }


  Future<List<LegacyAttachment>> fetchAttachments(String messageId) async {
    final rows = await _client
        .from('legacy_message_attachments')
        .select(
          'id, message_id, file_name, mime_type, kind, size_bytes, '
          'storage_path, envelope',
        )
        .eq('message_id', messageId)
        .order('created_at');
    return (rows as List).map((raw) {
      final row = raw as Map<String, dynamic>;
      return LegacyAttachment(
        id: row['id'] as String,
        messageId: row['message_id'] as String,
        fileName: row['file_name'] as String,
        mimeType: row['mime_type'] as String,
        kind: row['kind'] as String,
        sizeBytes: (row['size_bytes'] as num?)?.toInt() ?? 0,
        storagePath: row['storage_path'] as String,
        envelope: (row['envelope'] as Map).cast<String, dynamic>(),
      );
    }).toList();
  }

  Future<void> uploadEncryptedAttachment({
    required String messageId,
    required Uint8List encryptedBytes,
    required String fileName,
    required String mimeType,
    required String kind,
    required Map<String, dynamic> envelope,
  }) async {
    final safe = fileName.replaceAll(RegExp(r'[^\w.\-]+'), '_');
    final path =
        '$_uid/legacy/${DateTime.now().microsecondsSinceEpoch}-$safe.enc';
    await _client.storage.from('legacy-media').uploadBinary(
          path,
          encryptedBytes,
          fileOptions: const FileOptions(
            contentType: 'application/octet-stream',
          ),
        );
    await _client.from('legacy_message_attachments').insert({
      'message_id': messageId,
      'file_name': fileName,
      'mime_type': mimeType,
      'kind': kind,
      'size_bytes': encryptedBytes.length,
      'storage_path': path,
      'envelope': envelope,
    });
  }

  Future<Uint8List?> downloadAttachment(LegacyAttachment attachment) async {
    try {
      final signed = await _client.storage
          .from('legacy-media')
          .createSignedUrl(attachment.storagePath, 3600);
      final response = await http.get(Uri.parse(signed));
      if (response.statusCode != 200) return null;
      return response.bodyBytes;
    } catch (_) {
      return null;
    }
  }

  Future<String> create({
    required String title,
    required Map<String, dynamic> contentEnvelope,
    required String deliveryMode,
    required DateTime deliveryDate,
    required List<String> recipientIds,
  }) async {
    final row = await _client
        .from('legacy_messages')
        .insert({
          'author_id': _uid,
          'title': title.trim(),
          'content_envelope': contentEnvelope,
          'delivery_mode': deliveryMode,
          'delivery_date': deliveryDate.toIso8601String().split('T').first,
          // La policy INSERT n'autorise que le brouillon ; on scelle
          // ensuite par UPDATE, autorisé à l'auteur.
          'status': 'draft',
        })
        .select('id')
        .single();
    final id = row['id'] as String;
    for (final recipientId in recipientIds) {
      await _client.from('legacy_recipients').insert({
        'message_id': id,
        'user_id': recipientId,
        'release_order': 1,
      });
    }
    await _client
        .from('legacy_messages')
        .update({
          'status': 'sealed',
          'sealed_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', id)
        .eq('author_id', _uid);
    return id;
  }

  Future<void> delete(String id) async {
    final attachments = await fetchAttachments(id);
    if (attachments.isNotEmpty) {
      await _client.storage
          .from('legacy-media')
          .remove(attachments.map((a) => a.storagePath).toList());
    }
    await _client.rpc('delete_legacy_message', params: {'p_id': id});
  }

  Future<void> cancel(String id) {
    return _client
        .from('legacy_messages')
        .update({'status': 'cancelled'})
        .eq('id', id)
        .eq('author_id', _uid);
  }
}

final legacyMessagesRepositoryProvider = Provider<LegacyMessagesRepository>(
  (ref) => LegacyMessagesRepository(ref.watch(supabaseClientProvider)),
);

final myLegacyMessagesProvider =
    FutureProvider.autoDispose<List<LegacyMessageInfo>>(
      (ref) => ref.watch(legacyMessagesRepositoryProvider).fetchMine(),
    );

final legacyActivityTouchProvider = FutureProvider.autoDispose<void>(
  (ref) => ref.watch(legacyMessagesRepositoryProvider).touchActivity(),
);

final myLegacyDeathCaseProvider =
    FutureProvider.autoDispose<LegacyDeathCase?>(
      (ref) => ref.watch(legacyMessagesRepositoryProvider).fetchMyDeathCase(),
    );

final receivedLegacyMessagesProvider =
    FutureProvider.autoDispose<List<LegacyReceivedMessage>>(
      (ref) => ref.watch(legacyMessagesRepositoryProvider).fetchReceived(),
    );

final legacyRecipientOptionsProvider =
    FutureProvider.autoDispose<List<LegacyRecipientOption>>(
      (ref) =>
          ref.watch(legacyMessagesRepositoryProvider).fetchRecipientOptions(),
    );


final legacyAttachmentsProvider = FutureProvider.autoDispose
    .family<List<LegacyAttachment>, String>(
      (ref, messageId) =>
          ref.watch(legacyMessagesRepositoryProvider).fetchAttachments(messageId),
    );
