import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hire_iq/models/resume_submission.dart';
import 'package:hire_iq/providers/resume_submission_provider.dart';
import 'package:hire_iq/services/ai/ai_service.dart';
import 'package:hire_iq/services/resume_submission_service.dart';
import 'package:hire_iq/utils/app_theme.dart';
import 'package:hire_iq/widgets/score_indicator.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart' show Iconsax;
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
    ref.invalidate(userResumeSubmissionsProvider);
  }

  String _formatSectionTitle(String key) {
    List<String> parts = key.split('_');
    return parts
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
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
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 64),
          child: Center(
            child: userResumeSubmission.when(
              data: (data) {
                final analysisReport = data.analysisReport;
                final matchSummary = analysisReport?.matchSummary ?? "";

                return Column(
                  children: [
                    // Match summary and overall score
                    SizedBox(height: 32),
                    ScoreIndicator(score: data.analysisReport?.overallScore),
                    SizedBox(height: 8),
                    Text(
                      data.jobTitle,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 24),
                    Row(
                      spacing: 8,
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(LucideIcons.sparkles, size: 20),
                        Text(
                          "Analysis Summary",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(color: AppColors.primary, width: 3),
                        ),
                      ),
                      padding: EdgeInsets.fromLTRB(8, 6, 0, 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              matchSummary,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24),
                    Container(
                      color: Colors.black.withValues(alpha: 0.1),
                      height: 1.0,
                    ),
                    SizedBox(height: 24),
                    // ATS compatibility
                    FeedbackHeader(
                      score: analysisReport!.atsCompatibility.score,
                      title: "ATS Compatibility",
                    ),
                    ...analysisReport.atsCompatibility.issues.map(
                      (item) => FeedbackListItem(item: item),
                    ),
                    // -------------------------------------------------------------------------
                    // 5. SECTIONS ANALYSIS (Iterating through the Map)
                    // -------------------------------------------------------------------------
                    const SizedBox(height: 24),
                    Container(
                      color: Colors.black.withValues(alpha: 0.1),
                      height: 1.0,
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        "Section-by-section Breakdown",
                        style: TextStyle(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    ...analysisReport.sections.entries.map((entry) {
                      String title = _formatSectionTitle(
                        entry.key,
                      ); // Helper function to format the key
                      final analysis = entry.value;

                      return Column(
                        spacing: 16,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FeedbackHeader(score: analysis.score, title: title),
                          // Section Feedback
                          Text(
                            analysis.feedback,
                            style: const TextStyle(fontSize: 15),
                          ),

                          // Matched/Missing details (if present)
                         Column(
                           mainAxisAlignment: MainAxisAlignment.start,
                           crossAxisAlignment: CrossAxisAlignment.start,
                           spacing: 2,
                           children: [
                             if (analysis.matched?.isNotEmpty == true) ...[
                               Text(
                                 "Matched Details:",
                                 style: TextStyle(fontWeight: FontWeight.w500),
                               ),

                               Wrap(
                                 spacing: 4.0,
                                 runSpacing: 4.0,
                                 children: [
                                   ...analysis.matched!.map(
                                         (item) => KeywordBadge(
                                       keyword: item,
                                       color: Colors.green.shade600,
                                     ),
                                   ),
                                 ],
                               ),

                               const SizedBox(height: 8),
                             ],

                             if (analysis.missing?.isNotEmpty == true) ...[
                               const Text(
                                 "Missing Details:",
                                 style: TextStyle(fontWeight: FontWeight.w500),
                               ),
                               Wrap(
                                 spacing: 4.0,
                                 runSpacing: 4.0,
                                 children: [
                                   ...analysis.missing!.map(
                                         (item) => KeywordBadge(
                                       keyword: item,
                                       color: Colors.red.shade600,
                                     ),
                                   ),
                                 ],
                               ),
                             ],
                           ],
                         )
                        ],
                      );
                    }),
                    const SizedBox(height: 24),
                    Container(
                      color: Colors.black.withValues(alpha: 0.1),
                      height: 1.0,
                    ),
                    const SizedBox(height: 24),

                    // -----------------------------------------------------------
                    // Matched Keywords (Green Badges)
                    // -----------------------------------------------------------
                    const Text(
                      "Matched Keywords:",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Wrap(
                      spacing: 4.0,
                      runSpacing: 4.0,
                      alignment: WrapAlignment.center,
                      children: [
                        // Map matched keywords to green badges
                        ...analysisReport.keywords.matched.map(
                          (keyword) => KeywordBadge(
                            keyword: keyword,
                            color: Colors.green.shade600,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // -----------------------------------------------------------
                    // Missing Keywords (Red Badges)
                    // -----------------------------------------------------------
                    const Text(
                      "Missing Keywords:",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Wrap(
                      spacing: 4.0,
                      runSpacing: 4.0,
                      alignment: WrapAlignment.center,

                      children: [
                        // Map missing keywords to red badges
                        ...analysisReport.keywords.missing.map(
                          (keyword) => KeywordBadge(
                            keyword: keyword,
                            color: Colors.red.shade600,
                          ),
                        ),
                      ],
                    ),
                    // Suggestion
                    SizedBox(height: 24),
                    Container(
                      color: Colors.black.withValues(alpha: 0.1),
                      height: 1.0,
                    ),
                    SizedBox(height: 24),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Icon(LucideIcons.bot, color: Colors.white),
                      ),
                    ),
                    Text(
                      "Suggestion",
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 8),
                    ...analysisReport.suggestions.map(
                      (item) => FeedbackListItem(item: item, isPositive: true),
                    ),
                    // --- Divider ---
                    const SizedBox(height: 24),
                    Container(
                      color: Colors.black.withOpacity(0.1),
                      height: 1.0,
                    ),
                  ],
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
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _analyzeUserResume,
        child: Icon(LucideIcons.rotateCcw),
      ),
    );
  }
}

class FeedbackListItem extends StatelessWidget {
  final String item;
  final bool? isPositive;

  const FeedbackListItem({
    super.key,
    required this.item,
    this.isPositive = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      horizontalTitleGap: 2,
      contentPadding: EdgeInsets.fromLTRB(12, 0, 0, 0),
      leading: Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: isPositive! ? AppColors.primary : Colors.red,
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      title: Text(item, style: TextStyle(fontSize: 15)),
    );
  }
}

class FeedbackHeader extends StatelessWidget {
  final int score;
  final String title;

  const FeedbackHeader({super.key, required this.score, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Icon(LucideIcons.sparkles, size: 20,),
        Text(
          title,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        ScoreIndicator(score: score, size: 54),
      ],
    );
  }
}

class KeywordBadge extends StatelessWidget {
  final String keyword;
  final Color color;

  const KeywordBadge({required this.keyword, required this.color});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(keyword),
      backgroundColor: color.withOpacity(0.15),
      labelStyle: TextStyle(
        color: color,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      padding: EdgeInsets.all(2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.transparent),
      ),
    );
  }
}
