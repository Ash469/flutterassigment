import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/presentation/bloc/auth_state.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/feedback/presentation/pages/bug_description_page.dart';
import '../features/feedback/presentation/pages/home_shell_page.dart';
import '../features/feedback/presentation/pages/media_collection_page.dart';
import '../features/feedback/presentation/pages/thank_you_page.dart';
import '../features/feedback/presentation/pages/user_details_page.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

GoRouter createAppRouter(AuthBloc authBloc) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (context, state) {
      final authState = authBloc.state;
      final isAuthenticated = authState is Authenticated;
      final isOnLogin = state.matchedLocation == '/login';

      if (!isAuthenticated) {
        return isOnLogin ? null : '/login';
      }

      if (isOnLogin) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeShellPage(),
      ),
      GoRoute(
        path: '/user-details',
        builder: (context, state) => const UserDetailsPage(),
      ),
      GoRoute(
        path: '/bug-description',
        builder: (context, state) => const BugDescriptionPage(),
      ),
      GoRoute(
        path: '/media-collection',
        builder: (context, state) => const MediaCollectionPage(),
      ),
      GoRoute(
        path: '/thank-you',
        builder: (context, state) => const ThankYouPage(),
      ),
    ],
  );
}
