import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Asks before something that can't be undone.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String text,
  required String action,
  String cancel = 'Cancelar',
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(text),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(cancel)),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
