import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:hire_iq/utils/app_theme.dart';
// Note: We no longer need go_router imports here
// import 'package:go_router/go_router.dart';
// import 'package:hire_iq/utils/app_theme.dart'; // Ensure you have this import
import 'package:iconsax_flutter/iconsax_flutter.dart';


class AppBottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const AppBottomNavigation({
    required this.selectedIndex,
    required this.onItemSelected,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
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
            currentIndex: selectedIndex,
            onTap: onItemSelected,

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
                label: "History",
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