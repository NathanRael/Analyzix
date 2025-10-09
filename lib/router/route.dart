import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:hire_iq/screens/auth/login_screen.dart';
import 'package:hire_iq/screens/auth/register_screen.dart';
import 'package:hire_iq/screens/home/analysis_screen.dart';


final GoRouter appRouter = GoRouter(
  initialLocation: '/login',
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
  ],
);
