import 'package:flutter/material.dart';

class KeywordBadge extends StatelessWidget {
  final String keyword;
  final Color color;

  const KeywordBadge({super.key, required this.keyword, required this.color});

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
