import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hire_iq/screens/analysis/analysis_result_screen.dart';
import 'package:hire_iq/screens/analysis/analysis_screen.dart';
import 'package:hire_iq/screens/auth/login_screen.dart';
import 'package:hire_iq/screens/auth/register_screen.dart';
import 'package:hire_iq/screens/history/history_screen.dart';
import 'package:hire_iq/screens/offline_screen.dart';
import 'package:hire_iq/screens/profile/profile_screen.dart';

final _auth = FirebaseAuth.instance;

GoRouter appRouter(bool hasConnection) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: GoRouterRefreshStream(_auth.authStateChanges()),
    routes: <GoRoute>[
      GoRoute(
        path: '/login',
        builder: (BuildContext context, GoRouterState state) {
          return const LoginScreen();
        },
      ),
      GoRoute(
        path: '/register',
        builder: (BuildContext context, GoRouterState state) {
          return const RegisterScreen();
        },
      ),
      GoRoute(
        path: '/analysis',
        name: 'analysis',
        builder: (BuildContext context, GoRouterState state) =>
        const AnalysisScreen(),
      ),
      GoRoute(
        path: '/analysis/:resumeSubmissionId',
        builder: (BuildContext context, GoRouterState state) =>
            AnalysisResultScreen(
              resumeSubmissionId: "j0ccqTunN8LuUjJo65n2",
            ),
        /*AnalysisResultScreen(
            resumeSubmissionId: state.pathParameters["resumeSubmissionId"]!,
          ),*/
      ),
      GoRoute(
        path: '/offline',
        builder: (context, state) => const OfflineScreen(),
      ),
      GoRoute(
        path: '/history',
        name: 'history',
        builder: (BuildContext context, GoRouterState state) =>
        const HistoryScreen(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (BuildContext context, GoRouterState state) =>
        const ProfileScreen(),
      ),
    ],
    redirect: (context, state) {
      /*final goingOffline = !hasConnection;
      final viewingOfflinePage = state.matchedLocation == '/offline';

      if (goingOffline && !viewingOfflinePage) return '/offline';*/

      final user = _auth.currentUser;
      final inPublicRoute = [
        "/login",
        "/register",
      ].contains(state.matchedLocation);
      final loggingIn = state.matchedLocation == '/login';

      if (user == null) {
        return inPublicRoute ? null : "/login";
      }

      if (inPublicRoute) {
        return '/analysis';
      }

      return null;
    },
  );
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((event) {
      notifyListeners();
    });
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
