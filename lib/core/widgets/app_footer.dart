import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Signature at the bottom, the same as on the web.
class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '© '),
            TextSpan(
              text: 'reysoftech',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: '. All rights reserved.'),
          ],
        ),
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 12, color: AppColors.mutedForeground),
      ),
    );
  }
}
