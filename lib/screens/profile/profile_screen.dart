import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hire_iq/providers/auth_provider.dart';
import 'package:hire_iq/providers/resume_submission_provider.dart';
import 'package:hire_iq/providers/user_usage_provider.dart';
import 'package:hire_iq/services/auth_service.dart';
import 'package:hire_iq/utils/app_theme.dart';
import 'package:hire_iq/widgets/shared/app_bottom_navigation.dart';
import 'package:hire_iq/widgets/shared/stat_card.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _authService = AuthService();


  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(userUsageProvider);
    });
    super.initState();
  }


  @override
  Widget build(BuildContext context) {
    final activeUserAsync = ref.watch(activeUserProvider);
    final userResumeSubmissionsAsync = ref.watch(userResumeSubmissionsProvider);
    final userUsage = ref.watch(userUsageProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Profile",
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        actions: [
          IconButton(
            onPressed: _authService.signOut,
            icon: Icon(LucideIcons.logOut),
          ),
          SizedBox(width: 4),
        ],
        backgroundColor: Colors.white,
        elevation: 1,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(12),
          child: Container(color: Colors.black.withOpacity(0.1), height: 1.0),
        ),
      ),
      body: activeUserAsync.when(
        data: (activeUser) {
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.max,
              children: [
                SizedBox(height: 24),
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(
                      color: Colors.black.withOpacity(0.15),
                      width: 4,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      activeUser!.name.substring(0, 1),
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 8),
                Center(
                  child: Text(
                    activeUser.name,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                  ),
                ),
                Center(
                  child: Text(
                    activeUser.email,
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
                SizedBox(height: 32),
                Column(
                  mainAxisSize: MainAxisSize.max,
                  spacing: 12,
                  children: [
                    ...userResumeSubmissionsAsync.when(
                      data: (data) => [
                        StatCard(
                          name: "Analysis",
                          description: "Number of analyzed resumes",
                          value: data.length.toString(),
                          iconData: LucideIcons.fileScan,
                        ),
                        StatCard(
                          name: "Token left",
                          description: "Token left for daily analysis",
                          value: userUsage.when(
                            data: (data) => (data.dailyLimit - data.analysesCount).toString(),
                            error: (error, _) => "0",
                            loading: () => "...",
                          ),
                          iconData: LucideIcons.coins,
                        ),
                      ],
                      loading: () => [
                        StatCard(
                          name: "Analysis",
                          description: "Number of analyzed resumes",
                          value: "_",
                          iconData: LucideIcons.fileScan,
                        ),
                        StatCard(
                          name: "Token",
                          description: "Token left for daily analysis",
                          value: "_",
                          iconData: LucideIcons.coins,
                        ),
                      ],
                      error: (error, stack) => [Text('Error: $error')],
                    ),
                  ],
                ),
              ],
            ),
          );
        },
        error: (Object error, StackTrace stackTrace) {
          debugPrint("Error : $error");
          return Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 8,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 8,
                  children: [
                    Icon(Iconsax.warning_2, color: Colors.red),
                    Text(
                      "Error",
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
                Text(
                  error.toString(),
                  style: TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
        loading: () {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
