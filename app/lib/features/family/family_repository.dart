import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers.dart';

/// Cercle familial vu par l'utilisateur courant (avec son rôle dedans).
class MyCircle {
  const MyCircle({required this.id, required this.name, required this.role});

  final String id;
  final String name;
  final String role;
}

/// Membre d'un cercle, joint à son profil.
class CircleMemberInfo {
  const CircleMemberInfo({
    required this.userId,
    required this.displayName,
    required this.role,
    required this.isSelf,
  });

  final String userId;
  final String displayName;
  final String role;
  final bool isSelf;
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

/// Accès aux données « familles » : cercles, membres, invitations, profil.
class FamilyRepository {
  FamilyRepository(this._client);

  final SupabaseClient _client;

  SupabaseClient get client => _client;

  String get _uid => _client.auth.currentUser!.id;

  // ---------- Profil ----------

  Future<String> fetchDisplayName() async {
    final row = await _client
        .from('profiles')
        .select('display_name')
        .eq('id', _uid)
        .single();
    return row['display_name'] as String;
  }

  Future<void> updateDisplayName(String name) {
    return _client
        .from('profiles')
        .update({'display_name': name.trim()}).eq('id', _uid);
  }

  // ---------- Cercles ----------

  /// Cercles dont l'utilisateur est membre, avec son rôle.
  Future<List<MyCircle>> fetchMyCircles() async {
    final rows = await _client
        .from('circle_members')
        .select('role, circles(id, name)')
        .eq('user_id', _uid);

    return rows.map((row) {
      final circle = row['circles'] as Map<String, dynamic>;
      return MyCircle(
        id: circle['id'] as String,
        name: circle['name'] as String,
        role: row['role'] as String,
      );
    }).toList();
  }

  /// Membres d'un cercle (profils visibles car cercle commun — RLS).
  Future<List<CircleMemberInfo>> fetchCircleMembers(String circleId) async {
    final rows = await _client
        .from('circle_members')
        .select('user_id, role, profiles(display_name)')
        .eq('circle_id', circleId);

    return rows.map((row) {
      final profile = row['profiles'] as Map<String, dynamic>?;
      final userId = row['user_id'] as String;
      return CircleMemberInfo(
        userId: userId,
        displayName: profile?['display_name'] as String? ?? 'Membre',
        role: row['role'] as String,
        isSelf: userId == _uid,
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

final familyRepositoryProvider = Provider<FamilyRepository>(
  (ref) => FamilyRepository(ref.watch(supabaseClientProvider)),
);

/// Cercles de l'utilisateur courant (partagé entre l'accueil et la liste).
final myCirclesProvider = FutureProvider.autoDispose<List<MyCircle>>(
  (ref) => ref.watch(familyRepositoryProvider).fetchMyCircles(),
);

/// Nom affiché sur le profil, utilisé pour saluer l'utilisateur.
final displayNameProvider = FutureProvider.autoDispose<String>(
  (ref) => ref.watch(familyRepositoryProvider).fetchDisplayName(),
);
