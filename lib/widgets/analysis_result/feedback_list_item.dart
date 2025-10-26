import 'package:flutter/material.dart';
import 'package:hire_iq/utils/app_theme.dart';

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
