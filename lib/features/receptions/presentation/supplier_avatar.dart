import 'package:flutter/material.dart';

import '../../stock/domain/catalog.dart';

const _tones = [
  (Color(0xFFE0F2FE), Color(0xFF075985)),
  (Color(0xFFFFE4E6), Color(0xFF9F1239)),
  (Color(0xFFD1FAE5), Color(0xFF065F46)),
  (Color(0xFFEDE9FE), Color(0xFF5B21B6)),
  (Color(0xFFFEF3C7), Color(0xFF78350F)),
];

/// The supplier's initial, always in the same colour, as on the web.
class SupplierAvatar extends StatelessWidget {
  const SupplierAvatar(this.supplier, {super.key});

  final Supplier supplier;

  @override
  Widget build(BuildContext context) {
    final (background, text) = _tones[supplier.id % _tones.length];
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: 21,
        backgroundColor: background,
        child: Text(
          supplier.name.characters.firstOrNull?.toUpperCase() ?? '?',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: text),
        ),
      ),
    );
  }
}
