import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import 'catalog_controller.dart';
import 'product_image.dart';
import 'stock_units.dart';

Future<void> showProductSheet(BuildContext context, int productId) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  backgroundColor: Colors.white,
  builder: (context) => _ProductSheet(productId),
);

/// Everything about a product; follows the catalog while it is open.
class _ProductSheet extends ConsumerWidget {
  const _ProductSheet(this.productId);

  final int productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider).value;
    final product = catalog?.product(productId);
    if (catalog == null || product == null) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 40),
        child: Text('Este producto ya no está en el catálogo.', textAlign: TextAlign.center),
      );
    }
    final packs = [
      for (final p in catalog.presentations)
        if (p.productId == productId) p,
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(aspectRatio: 16 / 10, child: ProductImage(product)),
          ),
          const SizedBox(height: 16),
          Text(
            product.name,
            style: const TextStyle(
              fontFamily: headingFont,
              fontSize: 22,
              height: 1.2,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            [product.category.name, ?product.barcode].join(' · '),
            style: const TextStyle(fontSize: 14, color: AppColors.mutedForeground),
          ),
          const _SectionTitle('Stock'),
          StockByPlace(product: product, places: catalog.places),
          if (product.pendingUnits > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  const Icon(Icons.schedule, size: 20, color: AppColors.mutedForeground),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Incluye ${product.pendingUnits} und que registraste y aún no llegan al POS.',
                      style: const TextStyle(fontSize: 14, color: AppColors.mutedForeground),
                    ),
                  ),
                ],
              ),
            ),
          if (packs.isNotEmpty) ...[
            const _SectionTitle('Presentaciones'),
            for (final pack in packs)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    const Icon(Icons.inventory_2_outlined, color: AppColors.mutedForeground),
                    const SizedBox(width: 10),
                    Expanded(child: Text(pack.name, style: const TextStyle(fontSize: 15))),
                    Text(
                      '${pack.unitsTotal} und',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
          ],
          if (product.tracksExpiry)
            const Padding(
              padding: EdgeInsets.only(top: 14),
              child: Row(
                children: [
                  Icon(Icons.event_outlined, size: 20, color: AppColors.mutedForeground),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Se controla su fecha de vencimiento.',
                      style: TextStyle(fontSize: 14, color: AppColors.mutedForeground),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 4),
    child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
  );
}
