import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hire_iq/services/auth_service.dart';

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
      appBar: AppBar(title: Text("Analysis")),
      body: Center(
        child: FilledButton(
          onPressed: () {
            _authService.signOut();
          },
          child: Text("Logout"),
        ),
      ),
    );
  }
}
