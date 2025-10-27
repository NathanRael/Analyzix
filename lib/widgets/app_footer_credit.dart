import 'package:flutter/material.dart';
import 'package:hire_iq/services/config_service.dart';
import 'package:hire_iq/utils/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';

class AppFooterCredit extends StatefulWidget {
  const AppFooterCredit({super.key});

  @override
  State<AppFooterCredit> createState() => _AppFooterCreditState();
}

class _AppFooterCreditState extends State<AppFooterCredit> {
  @override
  Widget build(BuildContext context) {
    final cs = ConfigService();
    cs.init();
    final url = cs.ownerAccountLink;
    return Center(
      child: InkWell(
        onTap: () {
          launchUrl(Uri.parse(url));
        },
        borderRadius: BorderRadius.circular(8),
        splashColor: Colors.blue.withOpacity(0.2),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
          child: Text(
            'Created by Natanaël RALAIVOAVY',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.secondary,
              decoration: TextDecoration.underline,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

}
