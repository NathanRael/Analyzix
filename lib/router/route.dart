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
import 'package:hire_iq/utils/route_persistence_observer.dart';
import 'package:hire_iq/widgets/scaffold_with_navbar.dart';
import 'package:go_transitions/go_transitions.dart';

final _auth = FirebaseAuth.instance;

final route = GoRouter(
  initialLocation: '/login',
  refreshListenable: GoRouterRefreshStream(_auth.authStateChanges()),
  routes: <RouteBase>[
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
      path: '/analysis/:resumeSubmissionId',
      builder: (BuildContext context, GoRouterState state) =>
          AnalysisResultScreen(
            resumeSubmissionId: state.pathParameters["resumeSubmissionId"]!
                .trim(),
          ),
    ),
    GoRoute(
      path: '/offline',
      builder: (context, state) => const OfflineScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder:
          (
            BuildContext context,
            GoRouterState state,
            StatefulNavigationShell navigationShell,
          ) {
            return ScaffoldWithNavBar(navigationShell: navigationShell);
          },
      branches: <StatefulShellBranch>[
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: '/analysis',
              name: 'analysis',
              builder: (context, state) => const AnalysisScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: '/history',
              name: 'history',
              builder: (context, state) => const HistoryScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: '/profile',
              name: 'profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
  redirect: (context, state) async {
    final user = _auth.currentUser;
    final inPublicRoute = [
      "/login",
      "/register",
    ].contains(state.matchedLocation);

    if (user == null) {
      return inPublicRoute ? null : "/login";
    }

    if (inPublicRoute) {
      return '/analysis';
    }

    return null;
  },
);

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
