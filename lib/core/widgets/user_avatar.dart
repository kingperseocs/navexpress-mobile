import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// The person's circle: a little figure.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, this.size = 38});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.secondary,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Icon(Icons.person, size: size * 0.66, color: AppColors.navy),
      ),
    );
  }
}
