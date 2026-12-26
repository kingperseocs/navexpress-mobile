import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../domain/catalog.dart';
import '../domain/stock_level.dart';

/// Background, text and icon of each level, as on the web: never colour
/// alone.
({Color background, Color text, IconData icon}) levelLook(StockLevel level) => switch (level) {
  StockLevel.ok => (
    background: const Color(0xFFECFDF5),
    text: const Color(0xFF065F46),
    icon: Icons.check_circle_outline,
  ),
  StockLevel.low => (
    background: const Color(0xFFFEF9C3),
    text: const Color(0xFF854D0E),
    icon: Icons.warning_amber_rounded,
  ),
  StockLevel.critical => (
    background: const Color(0xFFFFEDD5),
    text: const Color(0xFF9A3412),
    icon: Icons.error_outline,
  ),
  StockLevel.out => (
    background: const Color(0xFFFFE4E6),
    text: const Color(0xFF9F1239),
    icon: Icons.remove_shopping_cart_outlined,
  ),
};

/// "✓ 24" in the colour of its level; [large] adds "und".
class StockUnits extends StatelessWidget {
  const StockUnits({super.key, required this.product, required this.place, this.large = false});

  final Product product;
  final Place place;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final units = product.unitsAt(place);
    // Not counted yet, or a place without levels: just the number.
    final level = product.trackStock && place.hasLevels ? product.levelAt(place) : null;
    final look = level == null
        ? (background: AppColors.secondary, text: AppColors.accent, icon: null)
        : levelLook(level);
    final text = product.trackStock ? '$units und' : 'Sin contar';
    final shown = product.trackStock && !large ? '$units' : text;

    return Semantics(
      label: '${place.name}: $text${level == null ? '' : ', ${level.label}'}',
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: large ? 10 : 6, vertical: large ? 5 : 2),
        decoration: BoxDecoration(color: look.background, borderRadius: BorderRadius.circular(8)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (look.icon case final icon?) ...[
              Icon(icon, size: large ? 18 : 13, color: look.text),
              SizedBox(width: large ? 5 : 3),
            ],
            Text(
              shown,
              style: TextStyle(
                fontSize: large ? 16 : 12,
                fontWeight: FontWeight.w700,
                color: look.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What is left at every place, one per line.
class StockByPlace extends StatelessWidget {
  const StockByPlace({super.key, required this.product, required this.places});

  final Product product;
  final List<Place> places;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final place in places)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                Icon(switch (place.kind) {
                  PlaceKind.warehouse => Icons.warehouse_outlined,
                  PlaceKind.store => Icons.storefront_outlined,
                  PlaceKind.vending => Icons.kitchen_outlined,
                }, color: AppColors.mutedForeground),
                const SizedBox(width: 10),
                Expanded(child: Text(place.name, style: const TextStyle(fontSize: 15))),
                const SizedBox(width: 8),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: StockUnits(product: product, place: place, large: true),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
