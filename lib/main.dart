import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart' show dotenv;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hire_iq/router/route.dart' show appRouter;
import 'package:hire_iq/services/connection_service.dart';
import 'package:hire_iq/utils/app_theme.dart' show AppTheme;
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'services/ai/ai_service.dart' show AiService;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final connectionService = ConnectionService();


  runApp(ProviderScope(child: MyApp(connectionService: connectionService)));
}

class MyApp extends StatelessWidget {
  final ConnectionService connectionService;

  const MyApp({super.key, required this.connectionService});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: connectionService.connectionStream,
      builder: (context, snapshot) {
        final hasConnection = snapshot.data ?? true;
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'HireIQ',
          theme: AppTheme().themeData,
          routerConfig: appRouter(hasConnection),
        );
      },
    );
  }
}
