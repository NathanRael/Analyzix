import 'package:flutter/material.dart';
import 'package:hire_iq/services/auth_service.dart';
import 'package:hire_iq/widgets/shared/app_bottom_navigation.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  final _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Analysis", style: TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 24
      ),), backgroundColor: Colors.white,elevation: 1,),
      bottomNavigationBar: AppBottomNavigation(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Center(
              child: FilledButton(
                onPressed: () {
                  _authService.signOut();
                },
                child: Text("Logout"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
