import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers.dart';
import '../family/family_repository.dart';
import '../family/invitations_screen.dart';
import '../notifications/notifications_screen.dart';

/// Contrôleur d'authentification : inscription, connexion, déconnexion.
///
/// C'est la « porte d'entrée » de l'app vers Supabase Auth. Les écrans
/// login/signup l'appellent via `ref.read(authControllerProvider.notifier)`.
///
/// Points importants :
/// - `signUp` envoie `display_name` dans `data` : c'est lu par le trigger
///   SQL `handle_new_user` côté Supabase pour créer la ligne dans `profiles`.
///   Si tu renommes la clé `display_name` ici, il faut modifier le trigger
///   SQL aussi (voir supabase/migrations).
/// - La session est gérée automatiquement par Supabase : dès qu'un
///   `signIn` réussit, `authStateProvider` (core/providers.dart) émet le
///   nouvel état, et le routeur redirige vers '/' tout seul.
/// - `AsyncNotifier` : Riverpod expose un état de chargement/erreur
///   (`authControllerProvider`) si tu en as besoin dans l'UI.
class AuthController extends AsyncNotifier<void> {
  SupabaseClient get _client => ref.read(supabaseClientProvider);

  /// Connexion avec email + mot de passe. Lève une [AuthException] en cas
  /// d'identifiants invalides (message affiché tel quel dans l'écran).
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _client.auth.signInWithPassword(email: email, password: password);
    // Évite d'afficher les données de la session précédente (ou vides)
    // jusqu'au prochain rechargement de l'application.
    ref.invalidate(myCirclesProvider);
    ref.invalidate(pendingInvitationsProvider);
    ref.invalidate(unreadNotificationsCountProvider);
  }

  /// Inscription. `displayName` est transmis à Supabase via `data` puis
  /// récupéré par le trigger SQL `handle_new_user` pour remplir `profiles`.
  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
  }) {
    return _client.auth.signUp(
      email: email,
      password: password,
      data: {'display_name': displayName},
    );
  }

  Future<void> signOut() => _client.auth.signOut();

  @override
  FutureOr<void> build() {}
}

/// Provider Riverpod exposant le [AuthController] à toute l'app.
final authControllerProvider =
    AsyncNotifierProvider<AuthController, void>(AuthController.new);
