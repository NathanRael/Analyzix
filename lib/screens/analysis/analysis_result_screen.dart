import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AnalysisResultScreen extends StatefulWidget {
  final String resumeSubmissionId;

  const AnalysisResultScreen({super.key, required this.resumeSubmissionId});

  @override
  State<AnalysisResultScreen> createState() => _AnalysisResultScreenState();
}

class _AnalysisResultScreenState extends State<AnalysisResultScreen> {
  @override
  Widget build(BuildContext context) {
    final resumeSubmissionId = widget.resumeSubmissionId;
    return Scaffold(
      appBar: AppBar(
        title: Text("Analysis Result"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.pop();
          },
        ),
      ),
      body: Center(
        child: Text("Analysis result for submission : $resumeSubmissionId"),
      ),
    );
  }
}
