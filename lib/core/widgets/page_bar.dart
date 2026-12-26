import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// The navy bar of the screens opened over the tabs.
class PageBar extends StatelessWidget implements PreferredSizeWidget {
  const PageBar({super.key, required this.title, this.subtitle, this.icon, this.actions});

  final String title;
  final String? subtitle;
  final IconData? icon;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) => AppBar(
    toolbarHeight: 64,
    backgroundColor: AppColors.navy,
    foregroundColor: Colors.white,
    title: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon case final icon?) ...[Icon(icon, size: 28), const SizedBox(width: 8)],
        Flexible(
          // The bar's height doesn't grow with the text.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: headingFont,
                    fontSize: 20,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (subtitle case final subtitle?)
                  Text(subtitle, style: const TextStyle(fontSize: 13, height: 1.2)),
              ],
            ),
          ),
        ),
      ],
    ),
    actions: actions,
  );
}
