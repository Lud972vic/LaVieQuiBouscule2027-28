import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/signup_screen.dart';
import '../features/home/home_screen.dart';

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
      ],
    );
  },
);
