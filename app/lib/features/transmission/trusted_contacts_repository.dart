/// Contacts de confiance (Phase 7, D-49) : désignation de deux parts A/B,
/// acceptation ou refus par le contact, retrait par le propriétaire.
library;

import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers.dart';

class TrustedContactInfo {
  const TrustedContactInfo({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.contactUserId,
    required this.displayName,
    required this.email,
    required this.relationship,
    required this.slot,
    required this.status,
    required this.active,
  });

  final String id;
  final String ownerId;
  final String? ownerName;
  final String? contactUserId;
  final String displayName;
  final String? email;
  final String? relationship;
  final String slot;
  final String status;
  final bool active;

  factory TrustedContactInfo.fromRow(Map<String, dynamic> row) {
    final owner = row['owner'] as Map<String, dynamic>?;
    return TrustedContactInfo(
      id: row['id'] as String,
      ownerId: row['owner_id'] as String,
      ownerName: owner?['display_name'] as String?,
      contactUserId: row['contact_user_id'] as String?,
      displayName: row['display_name'] as String? ?? 'Contact',
      email: row['email'] as String?,
      relationship: row['relationship'] as String?,
      slot: row['kit_share'] as String? ?? 'a',
      status: row['status'] as String? ?? 'pending',
      active: row['active'] as bool? ?? true,
    );
  }
}

class TrustedContactDesignation {
  const TrustedContactDesignation({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.slot,
    required this.status,
  });

  final String id;
  final String ownerId;
  final String ownerName;
  final String slot;
  final String status;
}

class TrustedContactsRepository {
  TrustedContactsRepository(this._client);

  final SupabaseClient _client;

  String get _uid => _client.auth.currentUser!.id;

  Future<List<TrustedContactInfo>> fetchMyContacts() async {
    final rows = await _client
        .from('trusted_contacts')
        .select(
          'id, owner_id, contact_user_id, display_name, email, relationship, '
          'kit_share, status, active, '
          'contact:profiles!trusted_contacts_contact_user_id_fkey(display_name)',
        )
        .eq('owner_id', _uid)
        .order('kit_share');
    return (rows as List)
        .map((row) => TrustedContactInfo.fromRow(row as Map<String, dynamic>))
        .toList();
  }

  Future<List<TrustedContactInfo>> fetchInvitations() async {
    final rows = await _client
        .from('trusted_contacts')
        .select(
          'id, owner_id, contact_user_id, display_name, email, relationship, '
          'kit_share, status, active, '
          'owner:profiles!trusted_contacts_owner_id_fkey(display_name)',
        )
        .eq('contact_user_id', _uid)
        .eq('status', 'pending');
    return (rows as List)
        .map((row) => TrustedContactInfo.fromRow(row as Map<String, dynamic>))
        .toList();
  }

  /// Désignations acceptées où l'utilisateur est le contact de confiance.
  Future<List<TrustedContactDesignation>> fetchMyDesignations() async {
    final rows = await _client
        .from('trusted_contacts')
        .select(
          'id, owner_id, kit_share, status, active, '
          'owner:profiles!trusted_contacts_owner_id_fkey(display_name)',
        )
        .eq('contact_user_id', _uid)
        .eq('status', 'accepted')
        .eq('active', true)
        .order('kit_share');
    return (rows as List).map((raw) {
      final row = raw as Map<String, dynamic>;
      final owner = row['owner'] as Map<String, dynamic>?;
      return TrustedContactDesignation(
        id: row['id'] as String,
        ownerId: row['owner_id'] as String,
        ownerName: owner?['display_name'] as String? ?? 'Un proche',
        slot: row['kit_share'] as String? ?? 'a',
        status: row['status'] as String? ?? 'accepted',
      );
    }).toList();
  }

  /// Dépose l'acte officiel puis crée le dossier de décès (grâce 14 jours).
  Future<int> reportDeath({
    required String ownerId,
    required Uint8List certificateBytes,
    required String fileName,
    required String mimeType,
    required String authority,
    String? reference,
    DateTime? issuedOn,
  }) async {
    final safe = fileName.replaceAll(RegExp(r'[^\w.\-]+'), '_');
    final path =
        '$ownerId/death-${DateTime.now().microsecondsSinceEpoch}-$safe';
    final storage = _client.storage.from('legacy-certificates');
    await storage.uploadBinary(
      path,
      certificateBytes,
      fileOptions: FileOptions(contentType: mimeType),
    );
    try {
      final data = await _client.rpc(
        'report_legacy_death',
        params: {
          'p_owner_id': ownerId,
          'p_certificate_path': path,
          'p_authority': authority.trim(),
          'p_reference': reference?.trim().isEmpty == true
              ? null
              : reference?.trim(),
          'p_issued_on': issuedOn?.toIso8601String().split('T').first,
        },
      );
      return (data as num?)?.toInt() ?? 0;
    } catch (_) {
      await storage.remove([path]);
      rethrow;
    }
  }

  Future<void> designate({
    required String slot,
    required String name,
    required String email,
    String? relationship,
  }) {
    return _client.rpc(
      'designate_trusted_contact',
      params: {
        'p_slot': slot,
        'p_name': name.trim(),
        'p_email': email.trim(),
        'p_relationship': relationship,
      },
    );
  }

  Future<void> respond(String id, {required bool accept}) {
    return _client.rpc(
      'respond_trusted_contact',
      params: {'p_id': id, 'p_accept': accept},
    );
  }

  Future<void> remove(String id) {
    return _client.from('trusted_contacts').delete().eq('id', id);
  }
}

final trustedContactsRepositoryProvider = Provider<TrustedContactsRepository>(
  (ref) => TrustedContactsRepository(ref.watch(supabaseClientProvider)),
);

final myTrustedContactsProvider =
    FutureProvider.autoDispose<List<TrustedContactInfo>>(
      (ref) => ref.watch(trustedContactsRepositoryProvider).fetchMyContacts(),
    );

final myDesignationsProvider =
    FutureProvider.autoDispose<List<TrustedContactDesignation>>(
      (ref) => ref.watch(trustedContactsRepositoryProvider).fetchMyDesignations(),
    );

final trustedContactInvitationsProvider =
    FutureProvider.autoDispose<List<TrustedContactInfo>>(
      (ref) => ref.watch(trustedContactsRepositoryProvider).fetchInvitations(),
    );
