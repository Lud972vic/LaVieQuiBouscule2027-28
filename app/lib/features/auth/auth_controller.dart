import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers.dart';

/// Contrôleur d'authentification : inscription, connexion, déconnexion.
class AuthController extends AsyncNotifier<void> {
  SupabaseClient get _client => ref.read(supabaseClientProvider);

  Future<void> signIn({required String email, required String password}) {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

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

final authControllerProvider =
    AsyncNotifierProvider<AuthController, void>(AuthController.new);
