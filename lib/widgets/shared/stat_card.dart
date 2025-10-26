import 'package:flutter/material.dart';
import 'package:hire_iq/utils/app_theme.dart';

class StatCard extends StatelessWidget {
  final String name;
  final String description;
  final String value;
  final IconData iconData;

  const StatCard({super.key, required this.name, required this.value, required this.description, required this.iconData});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.black45.withOpacity(0.02),
        border: Border.all(color: Colors.black.withOpacity(0.05), width: 1)
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 48,
            height: 48,
            margin: EdgeInsets.only(left: 12),
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.secondary,
                  AppColors.secondary.withOpacity(0.6),
                ],
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Icon(iconData, color: Colors.white),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                name,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black.withOpacity(0.7),
                ),
              ),
              Text(description, style: TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              // color: Colors.black.withOpacity(0.7),
              color: AppColors.secondary.withOpacity(0.7),
            ),
          ),
          SizedBox(
            width: 4,
          )
        ],
      ),
    );
  }
}
