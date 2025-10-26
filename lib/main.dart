import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart' show dotenv;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hire_iq/router/route.dart' show route;
import 'package:hire_iq/services/config_service.dart';
import 'package:hire_iq/services/connection_service.dart';
import 'package:hire_iq/utils/app_theme.dart' show AppTheme;
import 'package:shared_preferences/shared_preferences.dart'
    show SharedPreferences;

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SharedPreferences.getInstance();
  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final connectionService = ConnectionService();

  final configService = ConfigService();
  configService.init();

  runApp(ProviderScope(child: MyApp(connectionService: connectionService)));
}

class MyApp extends StatelessWidget {
  final ConnectionService connectionService;

  const MyApp({super.key, required this.connectionService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'HireIQ',
      theme: AppTheme().themeData,
      routerConfig: route,
    );
  }
}
