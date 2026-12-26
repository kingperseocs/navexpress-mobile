import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../stock/domain/catalog.dart';
import '../../stock/presentation/catalog_controller.dart';
import '../../stock/presentation/product_image.dart';

/// For what has no code, or one the camera can't read.
Future<ScanTarget?> showProductPicker(BuildContext context) => showModalBottomSheet<ScanTarget>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  backgroundColor: Colors.white,
  builder: (context) => const _ProductPicker(),
);

class _ProductPicker extends ConsumerStatefulWidget {
  const _ProductPicker();

  @override
  ConsumerState<_ProductPicker> createState() => _ProductPickerState();
}

class _ProductPickerState extends ConsumerState<_ProductPicker> {
  String _query = '';

  /// Chosen, but it can come by the unit or in a box.
  Product? _product;

  void _done(Product product, Presentation? presentation) =>
      Navigator.pop(context, (product: product, presentation: presentation));

  void _choose(Product product, Catalog catalog) {
    if (catalog.presentationsOf(product.id).isEmpty) return _done(product, null);
    FocusScope.of(context).unfocus();
    setState(() => _product = product);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider).value;
    if (catalog == null) return const SizedBox.shrink();

    if (_product case final product?) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: ProductThumbnail(product, size: 46),
              title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('¿Cómo llegó?'),
            ),
            ListTile(
              leading: const Icon(Icons.crop_square, color: AppColors.navy),
              title: const Text('Por unidad'),
              onTap: () => _done(product, null),
            ),
            for (final pack in catalog.presentationsOf(product.id))
              ListTile(
                leading: const Icon(Icons.inventory_2_outlined, color: AppColors.navy),
                title: Text('${pack.name} de ${pack.unitsTotal}'),
                onTap: () => _done(product, pack),
              ),
          ],
        ),
      );
    }

    final visible = [
      for (final p in catalog.products)
        if (p.matches(_query)) p,
    ];
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: FractionallySizedBox(
        heightFactor: 0.8,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: TextField(
                key: const Key('picker-search'),
                autofocus: true,
                onChanged: (text) => setState(() => _query = text),
                decoration: const InputDecoration(
                  hintText: 'Buscar producto o código',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
            Expanded(
              child: visible.isEmpty
                  ? const Center(child: Text('Ningún producto coincide'))
                  : ListView.builder(
                      itemCount: visible.length,
                      itemBuilder: (context, i) {
                        final product = visible[i];
                        return ListTile(
                          leading: ProductThumbnail(product, size: 46),
                          title: Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis),
                          subtitle: Text(product.category.name),
                          onTap: () => _choose(product, catalog),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
