import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hire_iq/models/resume_submission.dart'; // Import the model
import 'package:hire_iq/providers/resume_submission_provider.dart';
import 'package:hire_iq/utils/app_theme.dart';
import 'package:hire_iq/widgets/resume_analysis_card.dart'
    show ResumeAnalysisCard;
import 'package:hire_iq/widgets/shared/app_bottom_navigation.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart' show LucideIcons;

class _ScoreRange {
  final int min;
  final int max;
  final String label;

  _ScoreRange({required this.min, required this.max, required this.label});

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is _ScoreRange &&
        other.min == min &&
        other.max == max &&
        other.label == label;
  }

  @override
  int get hashCode => Object.hash(min, max, label);
}

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<ResumeSubmission> _filteredSubmissions = [];
  _ScoreRange? _selectedScoreRange;

  final List<_ScoreRange> _scoreRanges = [
    _ScoreRange(min: -1, max: -1, label: 'All'),
    _ScoreRange(min: 80, max: 100, label: '80-100'),
    _ScoreRange(min: 60, max: 79, label: '60-79'),
    _ScoreRange(min: 0, max: 59, label: '0-59'),
  ];

  @override
  void initState() {
    super.initState();
    _selectedScoreRange = _scoreRanges.first;
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
      _filterSubmissions(ref.read(userResumeSubmissionsProvider).value ?? []);
    });
  }

  void _filterSubmissions(List<ResumeSubmission> allSubmissions) {
    List<ResumeSubmission> tempFilteredSubmissions = allSubmissions;

    if (_searchQuery.isNotEmpty) {
      tempFilteredSubmissions = tempFilteredSubmissions
          .where((submission) =>
              submission.jobTitle.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              submission.jobDescription.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    if (_selectedScoreRange != null && _selectedScoreRange!.label != 'All') {
      tempFilteredSubmissions = tempFilteredSubmissions.where((submission) {
        final score = submission.analysisReport!.overallScore;
        return score >= _selectedScoreRange!.min && score <= _selectedScoreRange!.max;
      }).toList();
    }

    setState(() {
      _filteredSubmissions = tempFilteredSubmissions;
    });
  }

  Widget _resumeSubmissionSearchContainer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: "Search for your recent analysis",
            hintStyle: TextStyle(
              fontSize: 12,
              color: Colors.black12.withOpacity(0.8),
            ),
            prefixIcon: Icon(LucideIcons.search, size: 20),
          ),
        ),
        SizedBox(height: 16),
        Wrap(
          spacing: 8.0,
          runSpacing: 4.0,
          children: _scoreRanges.map((range) {
            return ChoiceChip(
              label: Text(range.label),
              selected: _selectedScoreRange == range,
              onSelected: (bool selected) {
                setState(() {
                  _selectedScoreRange = selected ? range : null;
                  _filterSubmissions(ref.read(userResumeSubmissionsProvider).value ?? []);
                });
              },
              showCheckmark: false,
              color:  WidgetStatePropertyAll(_selectedScoreRange == range ? AppColors.primary.withOpacity(0.2) : Colors.black45.withOpacity(0.05)),
              labelStyle: TextStyle(
                color: _selectedScoreRange == range ? AppColors.primary : Colors.black87,
                fontWeight: FontWeight.w500,
              ),
              side: BorderSide(color:Colors.transparent),
              // side: BorderSide(color:_selectedScoreRange == range ? Colors.transparent : Colors.black.withOpacity(0.1)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0),
                side: BorderSide(
                )
              ),
            );
          }).toList(),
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
          // Spacing was removed in previous iteration. Re-adding with SizedBox
          children: [
            Container(
              margin: EdgeInsets.only(left: 12),
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary,
                    AppColors.primary.withOpacity(0.6),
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
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "History",
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
                ),
                SizedBox(height: 4),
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
            color: Colors.black.withOpacity(0.1),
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: _resumeSubmissionSearchContainer(),
            ),
            SizedBox(
              height: 24,
            ),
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
                  // Only filter initially if _filteredSubmissions is empty or search/filter changed
                  if (_searchQuery.isEmpty && _selectedScoreRange == null && _filteredSubmissions.isEmpty) {
                     _filterSubmissions(submissions);
                  } else if (_searchQuery.isNotEmpty || _selectedScoreRange != null) {
                     _filterSubmissions(submissions);
                  }
                  if (submissions.isEmpty && _searchQuery.isEmpty && _selectedScoreRange == null) {
                    return const Center(
                      child: Text(
                        'No submission history found.',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    );
                  } else if (_filteredSubmissions.isEmpty && (_searchQuery.isNotEmpty || _selectedScoreRange != null)) {
                    return const Center(
                      child: Text(
                        'No matching submissions found.',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    );
                  } else if (_filteredSubmissions.isEmpty && _searchQuery.isEmpty && _selectedScoreRange == null) {
                    return const Center(
                      child: Text(
                        'No submission history found.',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    );
                  }
                  
                  return ListView.builder(
                    padding: const EdgeInsets.only(top: 8),
                    itemCount: _filteredSubmissions.length,
                    itemBuilder: (context, index) {
                      final submission = _filteredSubmissions[index];
                      return ResumeAnalysisCard(
                        submission: submission,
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
