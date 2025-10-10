import 'package:flutter/material.dart';
import 'package:hire_iq/widgets/shared/app_bottom_navigation.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("History")),
      bottomNavigationBar: AppBottomNavigation(),
      body: Center(
        child: Text("History")
      ),
    );
  }
}
