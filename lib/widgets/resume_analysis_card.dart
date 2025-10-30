import 'package:cloudinary_flutter/image/cld_image.dart';
import 'package:cloudinary_url_gen/transformation/adjust/adjust.dart';
import 'package:cloudinary_url_gen/transformation/transformation.dart';
import 'package:flutter/material.dart';
import 'package:hire_iq/models/resume_submission.dart' show ResumeSubmission;
import 'package:hire_iq/services/file_service.dart';
import 'package:hire_iq/utils/app_theme.dart' show AppColors;
import 'package:hire_iq/widgets/score_indicator.dart';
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
                  child: SizedBox(
                    // The height property is moved to the parent container for better control
                    height: 400,
                    width: double.infinity,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: CldImageWidget(
                        publicId: submission.resumePublicId ?? "1_vrty0h",
                        cloudinary: FileService().cloudinaryClient,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 4,
                  right: 4,
                  child: ScoreIndicator(
                    score: submission.analysisReport?.overallScore,
                    withWhiteBg: true,
                  ),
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
                Icon(LucideIcons.calendar, size: 20),
                SizedBox(width: 4),
                Text(
                  DateFormat.yMMMd().format(submission.createdAt),
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
            Container(
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: AppColors.primary.withOpacity(0.4),
                    width: 3,
                  ),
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
