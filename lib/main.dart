import 'package:flutter/material.dart';
import 'package:hire_iq/router/route.dart' show appRouter;
import 'package:hire_iq/utils/app_theme.dart' show AppTheme;
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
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
