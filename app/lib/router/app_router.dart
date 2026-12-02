import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/signup_screen.dart';
import '../features/family/circle_detail_screen.dart';
import '../features/family/circles_screen.dart';
import '../features/family/invitations_screen.dart';
import '../features/home/home_screen.dart';
import '../features/messaging/chat_screen.dart';
import '../features/messaging/conversations_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/profile/profile_screen.dart';

/// Routeur de l'application avec garde d'authentification :
/// non connecté → /login ; connecté → /.
final routerProvider = Provider<GoRouter>(
  (ref) {
    final authState = ref.watch(authStateProvider);

    return GoRouter(
      initialLocation: '/',
      redirect: (context, state) {
        final loggedIn = authState.value != null;
        final onAuthPage = state.matchedLocation == '/login' ||
            state.matchedLocation == '/signup';

        if (!loggedIn && !onAuthPage) return '/login';
        if (loggedIn && onAuthPage) return '/';
        return null;
      },
      routes: [
        GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
        GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
        GoRoute(
            path: '/signup', builder: (context, state) => const SignupScreen()),
        GoRoute(
            path: '/profile', builder: (context, state) => const ProfileScreen()),
        GoRoute(
            path: '/circles',
            builder: (context, state) => const CirclesScreen()),
        GoRoute(
          path: '/circles/:circleId',
          builder: (context, state) => CircleDetailScreen(
            circleId: state.pathParameters['circleId']!,
          ),
        ),
        GoRoute(
            path: '/invitations',
            builder: (context, state) => const InvitationsScreen()),
        GoRoute(
            path: '/conversations',
            builder: (context, state) => const ConversationsScreen()),
        GoRoute(
          path: '/chat/:conversationId',
          builder: (context, state) => ChatScreen(
            conversationId: state.pathParameters['conversationId']!,
            title: state.uri.queryParameters['title'] ?? 'Discussion',
          ),
        ),
        GoRoute(
            path: '/notifications',
            builder: (context, state) => const NotificationsScreen()),
      ],
    );
  },
);
