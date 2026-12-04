import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers.dart';

/// Aperçu d'un membre affiché sur une carte de cercle.
class CircleMemberPreview {
  const CircleMemberPreview({required this.displayName, this.avatarUrl});

  final String displayName;
  final String? avatarUrl;
}

/// Cercle familial vu par l'utilisateur courant (avec son rôle dedans).
class MyCircle {
  const MyCircle({
    required this.id,
    required this.name,
    required this.role,
    this.memberCount = 0,
    this.members = const [],
  });

  final String id;
  final String name;
  final String role;
  final int memberCount;
  final List<CircleMemberPreview> members;
}

/// Membre d'un cercle, joint à son profil.
class CircleMemberInfo {
  const CircleMemberInfo({
    required this.userId,
    required this.displayName,
    required this.role,
    required this.isSelf,
    this.avatarUrl,
  });

  final String userId;
  final String displayName;
  final String role;
  final bool isSelf;
  final String? avatarUrl;
}

/// Identité du profil courant.
class ProfileInfo {
  const ProfileInfo({required this.displayName, this.avatarUrl});

  final String displayName;
  final String? avatarUrl;
}

/// Invitation reçue par l'utilisateur courant.
class PendingInvitation {
  const PendingInvitation({
    required this.token,
    required this.circleName,
    required this.role,
    required this.invitedByName,
    required this.expiresAt,
  });

  final String token;
  final String circleName;
  final String role;
  final String invitedByName;
  final DateTime expiresAt;
}

/// Une invitation envoyée dans un cercle, encore en attente.
class CircleInvitation {
  const CircleInvitation({
    required this.id,
    required this.email,
    required this.role,
    required this.expiresAt,
    this.lastSentAt,
    required this.createdAt,
  });

  final String id;
  final String email;
  final String role;
  final DateTime expiresAt;
  final DateTime? lastSentAt;
  final DateTime createdAt;

  factory CircleInvitation.fromRow(Map<String, dynamic> row) {
    return CircleInvitation(
      id: row['id'] as String,
      email: row['email'] as String,
      role: row['role'] as String,
      expiresAt: DateTime.parse(row['expires_at'] as String),
      lastSentAt: row['last_sent_at'] == null
          ? null
          : DateTime.parse(row['last_sent_at'] as String),
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }
}

/// Accès aux données « familles » : cercles, membres, invitations, profil.
///
/// C'est la couche « données » du module famille : les écrans ne parlent
/// JAMAIS directement à Supabase, ils passent par [FamilyRepository].
/// Chaque méthode = une requête (ou une RPC) vers la base.
///
/// ⚠️ Points sensibles :
/// - `_uid` suppose qu'un utilisateur est connecté (`!`) — à n'appeler
///   que depuis des écrans derrière la garde d'auth du routeur.
/// - La sécurité réelle est assurée par les policies RLS en base :
///   si une requête renvoie vide ou échoue, regarde les policies SQL
///   avant de soupçonner ce fichier.
/// - Certaines opérations passent par des RPC (`create_circle`,
///   `my_pending_invitations`, `accept_invitation`, `decline_invitation`)
///   car la RLS rendrait la même chose impossible en requêtes directes.
class FamilyRepository {
  FamilyRepository(this._client);

  final SupabaseClient _client;

  SupabaseClient get client => _client;

  String get _uid => _client.auth.currentUser!.id;

  // ---------- Profil ----------

  Future<ProfileInfo> fetchProfile() async {
    final row = await _client
        .from('profiles')
        .select('display_name, avatar_url')
        .eq('id', _uid)
        .single();
    return ProfileInfo(
      displayName: row['display_name'] as String,
      avatarUrl: row['avatar_url'] as String?,
    );
  }

  Future<String> fetchDisplayName() async {
    return (await fetchProfile()).displayName;
  }

  Future<String?> fetchAvatarUrl() async {
    final row = await _client
        .from('profiles')
        .select('avatar_url')
        .eq('id', _uid)
        .single();
    return row['avatar_url'] as String?;
  }

  Future<void> updateDisplayName(String name) {
    return _client
        .from('profiles')
        .update({'display_name': name.trim()}).eq('id', _uid);
  }

  Future<void> updateAvatarUrl(String? avatarUrl) {
    return _client
        .from('profiles')
        .update({'avatar_url': avatarUrl}).eq('id', _uid);
  }

  /// Envoie la photo dans le bucket public « avatars »
  /// puis retourne son URL publique.
  Future<String> uploadAvatar({
    required Uint8List bytes,
    required String extension,
    required String mimeType,
  }) async {
    final cleanExt = extension.toLowerCase().replaceAll('.', '');
    final path =
        '$_uid/avatar-${DateTime.now().millisecondsSinceEpoch}.$cleanExt';
    await _client.storage.from('avatars').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: mimeType, upsert: true),
        );
    return _client.storage.from('avatars').getPublicUrl(path);
  }

  // ---------- Cercles ----------

  /// Cercles dont l'utilisateur est membre, avec son rôle,
  /// le nombre de membres et un aperçu des visages.
  Future<List<MyCircle>> fetchMyCircles() async {
    final rows = await _client
        .from('circle_members')
        .select('role, circles(id, name)')
        .eq('user_id', _uid);

    final bases = rows.map((row) {
      final circle = row['circles'] as Map<String, dynamic>;
      return (
        id: circle['id'] as String,
        name: circle['name'] as String,
        role: row['role'] as String,
      );
    }).toList();

    if (bases.isEmpty) return const [];

    final ids = bases.map((b) => b.id).toList();
    final memberRows = await _client
        .from('circle_members')
        .select('circle_id, profiles(display_name, avatar_url)')
        .inFilter('circle_id', ids);

    final membersByCircle = <String, List<CircleMemberPreview>>{};
    for (final row in memberRows) {
      final profile = row['profiles'] as Map<String, dynamic>?;
      final circleId = row['circle_id'] as String;
      membersByCircle.putIfAbsent(circleId, () => []).add(
        CircleMemberPreview(
          displayName: profile?['display_name'] as String? ?? 'Membre',
          avatarUrl: profile?['avatar_url'] as String?,
        ),
      );
    }

    return bases.map((b) {
      final members = membersByCircle[b.id] ?? const <CircleMemberPreview>[];
      return MyCircle(
        id: b.id,
        name: b.name,
        role: b.role,
        memberCount: members.length,
        members: members.take(4).toList(),
      );
    }).toList();
  }

  /// Membres d'un cercle (profils visibles car cercle commun — RLS).
  Future<List<CircleMemberInfo>> fetchCircleMembers(String circleId) async {
    final rows = await _client
        .from('circle_members')
        .select('user_id, role, profiles(display_name, avatar_url)')
        .eq('circle_id', circleId);

    return rows.map((row) {
      final profile = row['profiles'] as Map<String, dynamic>?;
      final userId = row['user_id'] as String;
      return CircleMemberInfo(
        userId: userId,
        displayName: profile?['display_name'] as String? ?? 'Membre',
        role: row['role'] as String,
        isSelf: userId == _uid,
        avatarUrl: profile?['avatar_url'] as String?,
      );
    }).toList();
  }

  /// Crée un cercle et en devient owner via la RPC atomique
  /// (insert direct impossible : la policy SELECT exige déjà
  /// une appartenance pour lire la ligne créée).
  Future<String> createCircle(String name) async {
    final circleId =
        await _client.rpc('create_circle', params: {'p_name': name.trim()});
    return circleId as String;
  }

  /// Renomme un cercle (owner/admin via la policy UPDATE).
  Future<void> renameCircle({required String circleId, required String name}) {
    return _client
        .from('circles')
        .update({'name': name.trim()})
        .eq('id', circleId);
  }

  /// Supprime définitivement un cercle (propriétaire uniquement,
  /// via la policy DELETE). Membres, discussions et invitations
  /// sont supprimés en cascade.
  Future<void> deleteCircle(String circleId) {
    return _client.from('circles').delete().eq('id', circleId);
  }

  /// Quitte un cercle dont on n'est pas propriétaire (RPC `leave_circle`).
  /// La base retire aussi l'accès au salon de discussion du cercle.
  Future<void> leaveCircle(String circleId) {
    return _client.rpc('leave_circle', params: {'p_circle_id': circleId});
  }

  /// Retire un membre du cercle (RPC `remove_circle_member`).
  ///
  /// Les règles (owner/admin, pas le propriétaire, pas un admin par un
  /// admin) sont appliquées en base : l'UI ne fait que masquer les actions
  /// impossibles.
  Future<void> removeMember({
    required String circleId,
    required String userId,
  }) {
    return _client.rpc(
      'remove_circle_member',
      params: {'p_circle_id': circleId, 'p_user_id': userId},
    );
  }

  /// Invite un membre par e-mail dans un cercle.
  Future<void> inviteToCircle({
    required String circleId,
    required String email,
    required String role,
  }) {
    return _client.from('invitations').insert({
      'circle_id': circleId,
      'email': email.trim().toLowerCase(),
      'role': role,
      'invited_by': _uid,
    });
  }

  /// Invitations en attente d'un cercle (owner/admin via la RLS).
  Future<List<CircleInvitation>> fetchCircleInvitations(String circleId) async {
    final rows = await _client
        .from('invitations')
        .select('id, email, role, expires_at, last_sent_at, created_at')
        .eq('circle_id', circleId)
        .eq('status', 'pending')
        .order('created_at', ascending: false);
    return (rows as List)
        .map((row) => CircleInvitation.fromRow(row as Map<String, dynamic>))
        .toList();
  }

  /// Relance une invitation : prolonge l'expiration de 14 jours.
  /// Retourne la nouvelle date d'expiration.
  Future<DateTime> resendInvitation(String invitationId) async {
    final expiresAt = await _client.rpc(
      'resend_invitation',
      params: {'p_invitation_id': invitationId},
    );
    return DateTime.parse(expiresAt as String);
  }

  /// Invitations en attente adressées à l'utilisateur courant.
  /// Passe par la RPC : la RLS masque le cercle à l'invité.
  Future<List<PendingInvitation>> fetchPendingInvitations() async {
    final rows = await _client.rpc('my_pending_invitations');

    return (rows as List).map((row) {
      return PendingInvitation(
        token: row['token'] as String,
        circleName: row['circle_name'] as String,
        role: row['role'] as String,
        invitedByName: row['invited_by_name'] as String,
        expiresAt: DateTime.parse(row['expires_at'] as String),
      );
    }).toList();
  }

  Future<String> acceptInvitation(String token) async {
    final circleId = await _client.rpc('accept_invitation', params: {'p_token': token});
    return circleId as String;
  }

  Future<void> declineInvitation(String token) {
    return _client.rpc('decline_invitation', params: {'p_token': token});
  }
}

/// Provider global du repository (un seul exemplaire pour toute l'app).
final familyRepositoryProvider = Provider<FamilyRepository>(
  (ref) => FamilyRepository(ref.watch(supabaseClientProvider)),
);

/// Invitations en attente d'un cercle — `autoDispose` : rechargé à chaque
/// visite et après un renvoi.
final circleInvitationsProvider = FutureProvider.autoDispose
    .family<List<CircleInvitation>, String>(
      (ref, circleId) =>
          ref.watch(familyRepositoryProvider).fetchCircleInvitations(circleId),
    );

/// Cercles de l'utilisateur courant (partagé entre l'accueil et la liste).
final myCirclesProvider = FutureProvider.autoDispose<List<MyCircle>>(
  (ref) => ref.watch(familyRepositoryProvider).fetchMyCircles(),
);

/// Nom affiché sur le profil, utilisé pour saluer l'utilisateur.
final displayNameProvider = FutureProvider.autoDispose<String>(
  (ref) => ref.watch(familyRepositoryProvider).fetchDisplayName(),
);

/// Photo de profil de l'utilisateur courant (null = initiales).
final profileAvatarUrlProvider = FutureProvider.autoDispose<String?>(
  (ref) => ref.watch(familyRepositoryProvider).fetchAvatarUrl(),
);
