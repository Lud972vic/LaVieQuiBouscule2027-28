/// « Mes mots pour demain » — messages différés (Phase 7, D-36).
///
/// Le contenu est chiffré **sur l'appareil** (AES-GCM) avant d'être stocké
/// dans `content_envelope`. La clé reste dans le stockage local et n'est
/// jamais envoyée au serveur. Si l'appareil est perdu, le contenu ne peut
/// plus être lu : c'est le prix de la confidentialité.
library;

import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers.dart';

class LegacyCryptoService {
  LegacyCryptoService(this._uid);

  final String _uid;
  final _algorithm = AesGcm.with256bits();
  Future<SecretKey>? _keyFuture;

  Future<SecretKey> _key() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString('legacy_key_$_uid');
    if (stored != null) return SecretKeyData(base64Decode(stored));
    final key = await _algorithm.newSecretKey();
    final bytes = await key.extractBytes();
    await prefs.setString('legacy_key_$_uid', base64Encode(bytes));
    return key;
  }

  Future<Map<String, dynamic>> encrypt(String text) async {
    final key = await (_keyFuture ??= _key());
    final nonce = _algorithm.newNonce();
    final box = await _algorithm.encrypt(
      utf8.encode(text),
      secretKey: key,
      nonce: nonce,
    );
    return {
      'v': 1,
      'alg': 'AES-GCM',
      'nonce': base64Encode(box.nonce),
      'cipher': base64Encode(box.cipherText),
      'mac': base64Encode(box.mac.bytes),
    };
  }

  Future<String?> decrypt(Map<String, dynamic> envelope) async {
    try {
      final key = await (_keyFuture ??= _key());
      final box = SecretBox(
        base64Decode(envelope['cipher'] as String),
        nonce: base64Decode(envelope['nonce'] as String),
        mac: Mac(base64Decode(envelope['mac'] as String)),
      );
      final clear = await _algorithm.decrypt(box, secretKey: key);
      return utf8.decode(clear);
    } catch (_) {
      return null;
    }
  }
}

final legacyCryptoProvider = Provider<LegacyCryptoService>((ref) {
  final uid = ref.watch(currentUserProvider)?.id ?? 'anonyme';
  return LegacyCryptoService(uid);
});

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

final legacyRecipientOptionsProvider =
    FutureProvider.autoDispose<List<LegacyRecipientOption>>(
      (ref) =>
          ref.watch(legacyMessagesRepositoryProvider).fetchRecipientOptions(),
    );
