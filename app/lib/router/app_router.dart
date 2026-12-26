import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers.dart';
import '../features/admin/admin_alerts_screen.dart';
import '../features/admin/admin_backup_screen.dart';
import '../features/admin/admin_beta_screen.dart';
import '../features/admin/admin_hub_screen.dart';
import '../features/admin/admin_moderation_screen.dart';
import '../features/admin/admin_security_screen.dart';
import '../features/admin/admin_subscriptions_screen.dart';
import '../features/admin/admin_users_screen.dart';
import '../features/ai/ai_assistant_screen.dart';
import '../features/ai/faq_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/reset_password_screen.dart';
import '../features/auth/signup_screen.dart';
import '../features/documents/document_editor_screen.dart';
import '../features/documents/documents_screen.dart';
import '../features/family/circle_detail_screen.dart';
import '../features/family/circles_screen.dart';
import '../features/family/invitations_screen.dart';
import '../features/family/invite_screen.dart';
import '../features/home/home_screen.dart';
import '../features/memories/album_detail_screen.dart';
import '../features/memories/albums_screen.dart';
import '../features/memories/story_screen.dart';
import '../features/messaging/chat_screen.dart';
import '../features/messaging/conversations_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/premium/premium_screen.dart';
import '../features/profile/preferences_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/search/global_search_screen.dart';
import '../features/transmission/legacy_audit_screen.dart';
import '../features/transmission/legacy_composer_screen.dart';
import '../features/transmission/legacy_death_review_screen.dart';
import '../features/transmission/legacy_email_monitor_screen.dart';
import '../features/transmission/legacy_inbox_screen.dart';
import '../features/transmission/legacy_messages_screen.dart';
import '../features/transmission/transmission_screen.dart';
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
        final onResetPage = state.matchedLocation == '/reset-password';
        final onAuthPage = state.matchedLocation == '/login' ||
            state.matchedLocation == '/signup';

        if (!loggedIn && !onAuthPage && !onResetPage) return '/login';
        if (loggedIn && onAuthPage) return '/';
        return null;
      },
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              AppShell(shell: navigationShell, path: state.uri.path),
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
                  path: '/circles/:circleId/albums',
                  builder: (context, state) => AlbumsScreen(
                    circleId: state.pathParameters['circleId']!,
                  ),
                ),
                GoRoute(
                  path: '/circles/:circleId/albums/:albumId',
                  builder: (context, state) => AlbumDetailScreen(
                    circleId: state.pathParameters['circleId']!,
                    albumId: state.pathParameters['albumId']!,
                    title: state.uri.queryParameters['title'] ?? 'Album',
                  ),
                ),
                GoRoute(
                  path: '/circles/:circleId/story',
                  builder: (context, state) => StoryScreen(
                    circleId: state.pathParameters['circleId']!,
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/invitations',
                  builder: (context, state) => const InvitationsScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/invite',
                  builder: (context, state) => const InviteScreen(),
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
                GoRoute(
                  path: '/preferences',
                  builder: (context, state) => const PreferencesScreen(),
                ),
                GoRoute(
                  path: '/transmission',
                  builder: (context, state) => const TransmissionScreen(),
                ),
              ],
            ),
          ],
        ),
        GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
        GoRoute(
          path: '/reset-password',
          builder: (context, state) => const ResetPasswordScreen(),
        ),
        GoRoute(
            path: '/signup', builder: (context, state) => const SignupScreen()),
        GoRoute(
          path: '/search',
          builder: (context, state) => const GlobalSearchScreen(),
        ),
        GoRoute(
          path: '/transmission/mots',
          builder: (context, state) => const LegacyMessagesScreen(),
        ),
        GoRoute(
          path: '/transmission/mots/nouveau',
          builder: (context, state) => const LegacyComposerScreen(),
        ),
        GoRoute(
          path: '/transmission/mots/recus',
          builder: (context, state) => const LegacyInboxScreen(),
        ),
        GoRoute(
          path: '/admin',
          builder: (context, state) => const AdminHubScreen(),
        ),
        GoRoute(
          path: '/admin/users',
          builder: (context, state) => const AdminUsersScreen(),
        ),
        GoRoute(
          path: '/admin/subscriptions',
          builder: (context, state) => const AdminSubscriptionsScreen(),
        ),
        GoRoute(
          path: '/admin/moderation',
          builder: (context, state) => const AdminModerationScreen(),
        ),
        GoRoute(
          path: '/admin/alerts',
          builder: (context, state) => const AdminAlertsScreen(),
        ),
        GoRoute(
          path: '/admin/deaths',
          builder: (context, state) => const LegacyDeathReviewScreen(),
        ),
        GoRoute(
          path: '/admin/backup',
          builder: (context, state) => const AdminBackupScreen(),
        ),
        GoRoute(
          path: '/admin/security',
          builder: (context, state) => const AdminSecurityScreen(),
        ),
        GoRoute(
          path: '/admin/audit',
          builder: (context, state) => const LegacyAuditScreen(),
        ),
        GoRoute(
          path: '/admin/emails',
          builder: (context, state) => const LegacyEmailMonitorScreen(),
        ),
        GoRoute(
          path: '/admin/beta',
          builder: (context, state) => const AdminBetaScreen(),
        ),
        GoRoute(
          path: '/faq',
          builder: (context, state) => const FaqScreen(),
        ),
        GoRoute(
          path: '/assistant',
          builder: (context, state) => const AiAssistantScreen(),
        ),
        GoRoute(
          path: '/premium',
          builder: (context, state) => const PremiumScreen(),
        ),
        GoRoute(
          path: '/chat/:conversationId',
          builder: (context, state) => ChatScreen(
            conversationId: state.pathParameters['conversationId']!,
            title: state.uri.queryParameters['title'] ?? 'Discussion',
            isDirect: state.uri.queryParameters['direct'] == '1',
          ),
        ),
      ],
    );
  },
);
