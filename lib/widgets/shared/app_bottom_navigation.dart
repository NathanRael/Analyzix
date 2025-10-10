import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hire_iq/utils/app_theme.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class AppBottomNavigation extends StatefulWidget {
  const AppBottomNavigation({super.key});

  @override
  State<AppBottomNavigation> createState() => _AppBottomNavigationState();
}

class _AppBottomNavigationState extends State<AppBottomNavigation> {
  final List<String> _routes = const ['/analysis', '/history', '/profile'];

  @override
  Widget build(BuildContext context) {
    final String currentPath = GoRouterState.of(context).matchedLocation;

    int currentIndex = _routes.indexWhere((route) {
      return currentPath == route || currentPath.startsWith('$route/');
    });

    if (currentIndex == -1) {
      currentIndex = 0;
    }

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.transparent,
            border: Border(
              top: BorderSide(color: Colors.black.withOpacity(0.1), width: 1),
            ),
          ),
          height: 86,
          width: double.infinity,
          child: BottomNavigationBar(
            elevation: 0,
            backgroundColor: Colors.transparent,
            currentIndex: currentIndex,
            onTap: (int index) {
              context.go(_routes[index]);
            },
            unselectedItemColor: Colors.black.withOpacity(0.7),
            selectedItemColor: AppColors.primary,
            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Iconsax.scan_copy, size: 24),
                label: "Analysis",
                activeIcon: Icon(Iconsax.scan, size: 24),
              ),
              BottomNavigationBarItem(
                icon: Icon(Iconsax.calendar_search_copy, size: 24),
                activeIcon: Icon(Iconsax.calendar_search, size: 24),
                label: "Analysis History",
              ),
              BottomNavigationBarItem(
                icon: Icon(Iconsax.user_copy, size: 24),
                activeIcon: Icon(Iconsax.user, size: 24),
                label: "Profile",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
