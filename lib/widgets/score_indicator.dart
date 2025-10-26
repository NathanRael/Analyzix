import 'package:flutter/material.dart';
import 'package:hire_iq/utils/app_theme.dart' show AppColors;

class ScoreIndicator extends StatelessWidget {
  final int? score;
  final double? size;
  final bool withWhiteBg;
  const ScoreIndicator({super.key, required this.score, this.size, this.withWhiteBg = false});

  Widget _buildScoreIndicator(BuildContext context) {
    final Color textColor;
    final Color indicatorColor;
    if (score == null) {
      return const SizedBox.shrink();
    }

    if (score! >= 80) {
      indicatorColor = AppColors.primary.withOpacity(0.1);
      textColor = AppColors.primary;
    } else if (score! >= 60) {
      indicatorColor = Colors.orange.shade50;
      textColor = Colors.orange.shade800;
    } else {
      indicatorColor = Colors.red.shade50;
      textColor = Colors.red.shade800;
    }

    return Container(
      decoration: BoxDecoration(
        color: withWhiteBg ? Colors.white : indicatorColor,
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: withWhiteBg ? textColor : Colors.transparent),
      ),
      width: size ?? 60,
      height: size ?? 60,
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
    return _buildScoreIndicator(context);
  }
}
