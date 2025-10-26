import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hire_iq/models/resume_submission.dart';
import 'package:hire_iq/providers/resume_submission_provider.dart';
import 'package:hire_iq/services/ai/ai_service.dart';
import 'package:hire_iq/services/resume_submission_service.dart';
import 'package:hire_iq/utils/app_theme.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart' show Iconsax;

class AnalysisResultScreen extends ConsumerStatefulWidget {
  final String resumeSubmissionId;

  const AnalysisResultScreen({super.key, required this.resumeSubmissionId});

  @override
  ConsumerState<AnalysisResultScreen> createState() =>
      _AnalysisResultScreenState();
}

class _AnalysisResultScreenState extends ConsumerState<AnalysisResultScreen> {
  final _aiService = AiService();
  final _resumeSubmissionService = ResumeSubmissionService();

  AsyncValue<ResumeSubmission> _getUserResumeSubmission() {
    final resumeSubmissionId = widget.resumeSubmissionId;
    return ref.watch(userResumeSubmissionProvider(resumeSubmissionId));
  }

  void _analyzeUserResume() async {
    final userResumeSubmission = _getUserResumeSubmission().value;
    if (userResumeSubmission == null) return;

    if (userResumeSubmission.analysisReport != null) {
      debugPrint("Analysis report already exists.");
      return;
    }

    final analysisReport = await _aiService.provideResumeAnalysisReport(
      resumeText: userResumeSubmission.resumeText!,
      jobTitle: userResumeSubmission.jobTitle,
      jobDescription: userResumeSubmission.jobDescription,
    );

    _resumeSubmissionService.updateResumeSubmissionAnalysisReport(
      userResumeSubmission.id,
      analysisReport,
    );
  }

  @override
  Widget build(BuildContext context) {
    final userResumeSubmission = _getUserResumeSubmission();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Analysis Result",
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.pop();
          },
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(12),
          child: Container(
            color: Colors.black.withValues(alpha: 0.1),
            height: 1.0,
          ),
        ),
      ),
      body: Center(
        child: userResumeSubmission.when(
          data: (data) {
            return Text(data.jobTitle);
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
            return Center(
              child: SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _analyzeUserResume,
        child: Text("Get"),
      ),
    );
  }
}
