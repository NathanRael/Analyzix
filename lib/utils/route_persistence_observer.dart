import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';

class RoutePersistenceObserver extends NavigatorObserver {
  static const String _keyLastRoute = 'last_route_path';

  // Save the current route whenever a new route is pushed or popped
  void _saveLastRoute(Route<dynamic> route) async {
    final settings = route.settings;
    if (settings.name != null && !settings.name!.startsWith('/login') && !settings.name!.startsWith("/register")) {
      final prefs = await SharedPreferences.getInstance();
      prefs.setString(_keyLastRoute, settings.name!);
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _saveLastRoute(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (newRoute != null) {
      _saveLastRoute(newRoute);
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (previousRoute != null) {
      _saveLastRoute(previousRoute);
    }
  }

  // Static method to retrieve the last saved route
  static Future<String?> getLastRoute() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLastRoute);
  }

  // Static method to clear the route (e.g., when logging out)
  static Future<void> clearLastRoute() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyLastRoute);
  }
}