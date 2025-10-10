import 'package:flutter/material.dart';
import 'package:hire_iq/widgets/shared/app_bottom_navigation.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Profile")),
      bottomNavigationBar: AppBottomNavigation(),
      body: Center(
          child: Text("Profile")
      ),
    );
  }
}
