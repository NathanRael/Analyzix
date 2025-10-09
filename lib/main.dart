import 'package:flutter/material.dart';
import 'package:hire_iq/router/route.dart' show appRouter;
import 'package:hire_iq/utils/app_theme.dart' show AppTheme;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'HireIQ',
      theme: AppTheme().themeData,
      routerConfig: appRouter,
    );
  }
}

