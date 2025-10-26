import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/cupertino.dart';

class ConfigService {
  final _remoteConfig = FirebaseRemoteConfig.instance;

  Future<void> init() async {
    await _remoteConfig.setDefaults(const {
      'daily_analysis_limit': 5,
    });

    await _remoteConfig.setConfigSettings(RemoteConfigSettings(
      fetchTimeout: const Duration(seconds: 10),
      minimumFetchInterval: const Duration(minutes: 15),
    ));

    try {
      await _remoteConfig.fetchAndActivate();
      debugPrint('Firebase Remote Config fetched and activated successfully.');
    } catch (e) {
      debugPrint('Error fetching Firebase Remote Config: $e');
    }
  }

  int get dailyLimit => _remoteConfig.getInt('daily_analysis_limit');
}
    