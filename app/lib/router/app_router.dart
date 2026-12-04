import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/signup_screen.dart';
import '../features/documents/document_editor_screen.dart';
import '../features/documents/documents_screen.dart';
import '../features/family/circle_detail_screen.dart';
import '../features/family/circles_screen.dart';
import '../features/family/invitations_screen.dart';
import '../features/home/home_screen.dart';
import '../features/messaging/chat_screen.dart';
import '../features/messaging/conversations_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/profile/profile_screen.dart';
import '../ui/app_shell.dart';

/// Routeur de l'application avec garde d'authentification :
/// non connecté → /login ; connecté → /.
///
/// Les cinq rubriques principales vivent dans un [StatefulShellRoute]
/// (barre de navigation persistante, état conservé par onglet).
/// Le chat et les écrans d'authentification restent plein écran.
final routerProvider = Provider<GoRouter>(
  (ref) {
    // Le routeur ne doit JAMAIS être recréé : chaque émission du stream
    // d'auth (refresh de token automatique, etc.) détruirait la pile de
    // navigation et rendrait les taps intermittents. On utilise un
    // refreshListenable pour relancer uniquement la redirection.
    final refresh = ValueNotifier<int>(0);
    ref.onDispose(refresh.dispose);
    // Ne déclencher le rafraîchissement du routeur que lors d'un vrai
    // changement d'état connecté/déconnecté : les émissions intermédiaires
    // (refresh de token, etc.) ne doivent PAS relancer une redirection en
    // pleine transition de page (assertion _dependents.isEmpty).
    var wasLoggedIn = ref.read(authStateProvider).value != null;
    ref.listen(authStateProvider, (_, next) {
      final isLoggedIn = next.value != null;
      if (isLoggedIn != wasLoggedIn) {
        wasLoggedIn = isLoggedIn;
        refresh.value++;
      }
    });

    return GoRouter(
      refreshListenable: refresh,
      initialLocation: '/',
      redirect: (context, state) {
        final loggedIn = ref.read(authStateProvider).value != null;
        final onAuthPage = state.matchedLocation == '/login' ||
            state.matchedLocation == '/signup';

        if (!loggedIn && !onAuthPage) return '/login';
        if (loggedIn && onAuthPage) return '/';
        return null;
      },
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              AppShell(shell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (context, state) => const HomeScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/circles',
                  builder: (context, state) => const CirclesScreen(),
                ),
                GoRoute(
                  path: '/circles/:circleId',
                  builder: (context, state) => CircleDetailScreen(
                    circleId: state.pathParameters['circleId']!,
                  ),
                ),
                GoRoute(
                  path: '/circles/:circleId/documents',
                  builder: (context, state) => CircleDocumentsScreen(
                    circleId: state.pathParameters['circleId']!,
                  ),
                ),
                GoRoute(
                  path: '/circles/:circleId/documents/:documentId',
                  builder: (context, state) => DocumentEditorScreen(
                    circleId: state.pathParameters['circleId']!,
                    documentId: state.pathParameters['documentId']!,
                  ),
                ),
                GoRoute(
                  path: '/invitations',
                  builder: (context, state) => const InvitationsScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/conversations',
                  builder: (context, state) => const ConversationsScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/notifications',
                  builder: (context, state) => const NotificationsScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/profile',
                  builder: (context, state) => const ProfileScreen(),
                ),
              ],
            ),
          ],
        ),
        GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
        GoRoute(
            path: '/signup', builder: (context, state) => const SignupScreen()),
        // Éditeur de document ouvert en plein écran depuis une modale
        // (aperçu dans le chat ou liste des cercles). Route hors du shell :
        // la navigation depuis une modale est fiable et le retour ramène
        // à l'écran d'origine.
        GoRoute(
          path: '/document-editor/:circleId/:documentId',
          builder: (context, state) => DocumentEditorScreen(
            circleId: state.pathParameters['circleId']!,
            documentId: state.pathParameters['documentId']!,
          ),
        ),
        GoRoute(
          path: '/chat/:conversationId',
          builder: (context, state) => ChatScreen(
            conversationId: state.pathParameters['conversationId']!,
            title: state.uri.queryParameters['title'] ?? 'Discussion',
          ),
        ),
      ],
    );
  },
);
