import 'package:flutter/material.dart';

import '../../../core/widgets/empty_state.dart';

/// A tab whose module isn't built yet.
class ComingSoonPage extends StatelessWidget {
  const ComingSoonPage({super.key, required this.icon, required this.title, required this.text});

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) =>
      EmptyState(icon: icon, title: title, text: '$text\nMuy pronto.');
}
