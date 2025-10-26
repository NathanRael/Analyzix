import 'package:flutter/material.dart';
import 'package:hire_iq/models/resume_submission.dart' show ResumeSubmission;
import 'package:hire_iq/utils/app_theme.dart' show AppColors;
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ResumeAnalysisCard extends StatelessWidget {
  final ResumeSubmission submission;
  final VoidCallback onTap;

  const ResumeAnalysisCard({
    super.key,
    required this.submission,
    required this.onTap,
  });

  Widget _buildScoreIndicator(BuildContext context) {
    final int? score = submission.analysisReport?.overallScore;
    final Color indicatorColor;
    final Color textColor;

    if (score == null) {
      return const SizedBox.shrink();
    }

    if (score >= 80) {
      indicatorColor = AppColors.primary.withOpacity(0.1);
      // indicatorColor = Colors.green.shade50;
      textColor = AppColors.primary;
      // textColor = Colors.green.shade800;
    } else if (score >= 60) {
      indicatorColor = Colors.orange.shade50;
      textColor = Colors.orange.shade800;
    } else {
      indicatorColor = Colors.red.shade50;
      textColor = Colors.red.shade800;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        // color: indicatorColor,
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: textColor),
      ),
      width: 60,
      height: 60,
      child: Center(
        child: Text(
          '$score%',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final matchSummary =
        "${submission.analysisReport?.matchSummary.substring(0, 140)}..." ??
        "No feedback yet";
    return Card(
      elevation: 1,
      color: Colors.white,
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                  ),
                  child: Image.asset(
                    "assets/images/resume-example.jpg",
                    fit: BoxFit.cover,
                    height: 200,
                    width: double.infinity,
                    alignment: Alignment.topRight,
                  ),
                ),
                Positioned(
                  bottom: 4,
                  right: 4,
                  child: _buildScoreIndicator(context),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    submission.jobTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  LucideIcons.calendar,
                  size: 20,
                ),
                SizedBox(width: 4),
                Text(
                  DateFormat.yMMMd().format(submission.createdAt),
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            Container(
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: AppColors.primary.withOpacity(0.4), width: 3),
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
                      style: const TextStyle(fontSize: 15),
                    ),
                  ),
                ],
              ),
            ),
            FilledButton(
              onPressed: onTap,
              style: ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(AppColors.secondary),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 8,
                children: [Text("Details"), Icon(LucideIcons.arrowRight)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
