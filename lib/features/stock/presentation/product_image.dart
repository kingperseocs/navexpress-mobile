import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../domain/catalog.dart';
import 'category_look.dart';

/// Photos already seen stay on the phone, to show them without connection.
/// A product's new photo has a new address, so a saved one never gets old.
final _photoCache = CacheManager(
  Config('productPhotos', stalePeriod: const Duration(days: 180), maxNrOfCacheObjects: 2000),
);

/// The product's photo, or an illustration of its category when it has none
/// or it can't be loaded.
class ProductImage extends StatelessWidget {
  const ProductImage(this.product, {super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final placeholder = CategoryPlaceholder(product.category);
    final url = product.imageUrl;
    if (url == null) return placeholder;
    return LayoutBuilder(
      builder: (context, constraints) => CachedNetworkImage(
        imageUrl: url,
        cacheManager: _photoCache,
        fit: BoxFit.cover,
        width: constraints.maxWidth,
        height: constraints.maxHeight,
        // Decoded at the size it is shown: long lists stay light.
        memCacheWidth: (constraints.maxWidth * MediaQuery.devicePixelRatioOf(context)).ceil(),
        fadeInDuration: const Duration(milliseconds: 150),
        placeholder: (_, _) => placeholder,
        errorWidget: (_, _, _) => placeholder,
      ),
    );
  }
}

/// Small square photo for lists.
class ProductThumbnail extends StatelessWidget {
  const ProductThumbnail(this.product, {super.key, required this.size});

  final Product product;
  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: SizedBox.square(dimension: size, child: ProductImage(product)),
  );
}

class CategoryPlaceholder extends StatelessWidget {
  const CategoryPlaceholder(this.category, {super.key});

  final Category category;

  @override
  Widget build(BuildContext context) {
    final colors = categoryColors(category.id);
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest.shortestSide;
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors.light, colors.dark],
              ),
            ),
            child: ClipRect(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Positioned(right: -size * 0.25, top: -size * 0.3, child: _Bubble(size * 0.8)),
                  Positioned(left: -size * 0.2, bottom: -size * 0.3, child: _Bubble(size * 0.6)),
                  Icon(categoryIcon(category.icon), size: size * 0.46, color: colors.icon),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.size);

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(color: Color(0x55FFFFFF), shape: BoxShape.circle),
  );
}
