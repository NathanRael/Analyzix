import 'package:flutter/material.dart';
import 'package:hire_iq/widgets/score_indicator.dart';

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