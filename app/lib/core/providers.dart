import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Client Supabase unique pour toute l'application.
/// Initialisé dans main() avant runApp.
final supabaseClientProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

/// État d'authentification : session courante (null = non connecté).
/// Stream réactif — l'UI se met à jour à la connexion/déconnexion.
final authStateProvider = StreamProvider<Session?>(
  (ref) => ref.watch(supabaseClientProvider).auth.onAuthStateChange
      .map((state) => state.session),
);

/// Utilisateur courant ( raccourci de la session ).
final currentUserProvider = Provider<User?>(
  (ref) => ref.watch(authStateProvider).value?.user,
);
