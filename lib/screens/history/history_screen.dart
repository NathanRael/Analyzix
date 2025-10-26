import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hire_iq/providers/resume_submission_provider.dart';
import 'package:hire_iq/utils/app_theme.dart';
import 'package:hire_iq/widgets/resume_analysis_card.dart'
    show ResumeAnalysisCard;
import 'package:hire_iq/widgets/shared/app_bottom_navigation.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart' show LucideIcons;

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  Widget _resumeSubmissionSearchContainer() {
    return Column(
      spacing: 24,
      children: [
        TextField(
          onChanged: (value) {},
          decoration: InputDecoration(
            hintText: "Find your history",
            hintStyle: TextStyle(
              fontSize: 12,
              color: Colors.black12.withValues(alpha: 0.8),
            ),
            prefixIcon: Icon(LucideIcons.search, size: 20),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final submissionsAsync = ref.watch(userResumeSubmissionsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          spacing: 12,
          children: [
            Container(
              margin: EdgeInsets.only(left: 12),
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary,
                    AppColors.primary.withValues(alpha: 0.6),
                  ],
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Icon(Iconsax.calendar_search, color: Colors.white),
              ),
            ),
            Column(
              spacing: 4,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "History",
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
                ),
                Text(
                  "Find your recent analysis",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ],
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
      bottomNavigationBar: AppBottomNavigation(),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            SizedBox(
              height: 16,
            ),
            _resumeSubmissionSearchContainer(),
            Expanded(
              child: submissionsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text('An error occurred: $error', textAlign: TextAlign.center),
                  ),
                ),
                data: (submissions) {
                  if (submissions.isEmpty) {
                    return const Center(
                      child: Text(
                        'No submission history found.',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    );
                  }
                  // The ListView.builder now has a constrained height and will render correctly.
                  return ListView.builder(
                    padding: const EdgeInsets.only(top: 8),
                    itemCount: 4,
                    // itemCount: submissions.length,
                    itemBuilder: (context, index) {
                      final submission = submissions[0];
                      // final submission = submissions[index];
                      return ResumeAnalysisCard(
                        submission: submission,
                        // FIX: Re-added navigation to the detail page
                        onTap: () {
                            context.push("/analysis/${submission.id}");
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
