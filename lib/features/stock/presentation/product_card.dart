import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../domain/catalog.dart';
import 'product_image.dart';
import 'stock_units.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.places, required this.onTap});

  final Product product;
  final List<Place> places;
  final VoidCallback onTap;

  static const _nameStyle = TextStyle(fontSize: 14, height: 1.2, fontWeight: FontWeight.w600);
  static const _smallStyle = TextStyle(fontSize: 12, height: 1.2, color: AppColors.mutedForeground);

  /// Height of a card [width] wide: every card is the same whatever its
  /// name, and grows with the phone's text size.
  static double heightFor(double width, int places, TextScaler scaler) =>
      width * 0.75 +
      20 + // padding
      scaler.scale(14) * 1.2 * 2 +
      scaler.scale(12) * 1.2 +
      4 +
      places * (scaler.scale(12) * 1.4 + 9) +
      8;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(aspectRatio: 4 / 3, child: ProductImage(product)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: _nameStyle,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      product.category.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _smallStyle,
                    ),
                    const Spacer(),
                    if (!product.trackStock)
                      const Text('Sin contar todavía', style: _smallStyle)
                    else
                      for (final place in places)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  place.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: _smallStyle,
                                ),
                              ),
                              const SizedBox(width: 4),
                              // A long figure shrinks instead of pushing the name out.
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 92),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: StockUnits(product: product, place: place),
                                ),
                              ),
                            ],
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
