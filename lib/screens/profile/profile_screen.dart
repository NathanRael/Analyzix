import 'package:flutter/material.dart';
import 'package:hire_iq/services/auth_service.dart';
import 'package:hire_iq/widgets/shared/app_bottom_navigation.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authService = AuthService();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Profile")),
      bottomNavigationBar: AppBottomNavigation(),
      body: Center(
          child:  FilledButton(
            onPressed: () {
              _authService.signOut();
            },
            child: Text("Logout"),
          ),
      ),
    );
  }
}
