import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../domain/catalog.dart';
import 'catalog_controller.dart';
import 'catalog_missing.dart';
import 'product_card.dart';
import 'product_sheet.dart';

/// Shared so the scanner can send people here to search by hand.
final stockSearchFocusProvider = Provider<FocusNode>((ref) {
  final node = FocusNode();
  ref.onDispose(node.dispose);
  return node;
});

class StockPage extends ConsumerStatefulWidget {
  const StockPage({super.key});

  @override
  ConsumerState<StockPage> createState() => _StockPageState();
}

class _StockPageState extends ConsumerState<StockPage> {
  final _search = TextEditingController();
  int? _categoryId;
  bool _lowOnly = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _sync() => ref.read(catalogSyncProvider.notifier).sync();

  void _clearFilters() => setState(() {
    _search.clear();
    _categoryId = null;
    _lowOnly = false;
  });

  @override
  Widget build(BuildContext context) {
    final sync = ref.watch(catalogSyncProvider);
    final catalog = ref.watch(catalogProvider).value;

    if (catalog == null) return const CatalogMissing();

    final category = catalog.categories.where((c) => c.id == _categoryId).firstOrNull;
    final lowCount = catalog.products.where(catalog.isRunningLow).length;
    final visible = [
      for (final p in catalog.products)
        if ((category == null || p.category.id == category.id) &&
            (!_lowOnly || catalog.isRunningLow(p)) &&
            p.matches(_search.text))
          p,
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: TextField(
            key: const Key('stock-search'),
            controller: _search,
            focusNode: ref.watch(stockSearchFocusProvider),
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Buscar producto o código',
              prefixIcon: const Icon(Icons.search),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Borrar búsqueda',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(_search.clear),
                    ),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            spacing: 8,
            children: [
              _FilterChip(
                label: 'Todos',
                selected: category == null && !_lowOnly,
                onTap: () => setState(() {
                  _categoryId = null;
                  _lowOnly = false;
                }),
              ),
              _FilterChip(
                label: 'Por reponer ($lowCount)',
                icon: Icons.warning_amber_rounded,
                selected: _lowOnly,
                onTap: () => setState(() => _lowOnly = !_lowOnly),
              ),
              for (final c in catalog.categories)
                _FilterChip(
                  label: c.name,
                  selected: c.id == category?.id,
                  onTap: () => setState(() => _categoryId = c.id == category?.id ? null : c.id),
                ),
            ],
          ),
        ),
        _SyncLine(count: visible.length, syncedAt: catalog.syncedAt, sync: sync),
        Expanded(
          child: visible.isEmpty
              ? _NoResults(empty: catalog.products.isEmpty, onClear: _clearFilters)
              : RefreshIndicator(
                  onRefresh: _sync,
                  child: _ProductGrid(
                    // Other filters start again from the first ones.
                    key: ValueKey((category?.id, _lowOnly, _search.text)),
                    products: visible,
                    places: catalog.placesWithLevels,
                  ),
                ),
        ),
      ],
    );
  }
}

/// Shows a few products and adds more as the person scrolls, so only the
/// photos they get to are asked for.
class _ProductGrid extends StatefulWidget {
  const _ProductGrid({super.key, required this.products, required this.places});

  final List<Product> products;
  final List<Place> places;

  @override
  State<_ProductGrid> createState() => _ProductGridState();
}

class _ProductGridState extends State<_ProductGrid> {
  static const _batch = 6;
  static const _gap = 12.0;
  static const _side = 16.0;

  int _shown = _batch;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / 220).ceil().clamp(2, 6);
        final width = (constraints.maxWidth - _side * 2 - _gap * (columns - 1)) / columns;
        final height = ProductCard.heightFor(
          width,
          widget.places.length,
          MediaQuery.textScalerOf(context),
        );
        // At least a row more than fits: there is always something to scroll.
        final fits = columns * ((constraints.maxHeight / height).ceil() + 1);
        final count = min(max(_shown, fits), widget.products.length);
        final more = count < widget.products.length;

        return NotificationListener<ScrollUpdateNotification>(
          onNotification: (n) {
            // From the count drawn, so several moves in one frame add one batch.
            if (more && n.metrics.extentAfter < 80 && _shown <= count) {
              setState(() => _shown = count + _batch);
            }
            return false;
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(_side, 4, _side, 0),
                sliver: SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: _gap,
                    mainAxisSpacing: _gap,
                    mainAxisExtent: height,
                  ),
                  itemCount: count,
                  itemBuilder: (context, i) {
                    final product = widget.products[i];
                    return ProductCard(
                      key: ValueKey(product.id),
                      product: product,
                      places: widget.places,
                      onTap: () => showProductSheet(context, product.id),
                    );
                  },
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  // The scanner button stands over the bar.
                  padding: const EdgeInsets.fromLTRB(_side, 16, _side, 32),
                  child: Text(
                    more ? 'Desliza para ver más ($count de ${widget.products.length})' : '',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, color: AppColors.mutedForeground),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// How many products are shown and how old the figures are.
class _SyncLine extends StatelessWidget {
  const _SyncLine({required this.count, required this.syncedAt, required this.sync});

  final int count;
  final DateTime syncedAt;
  final CatalogSyncState sync;

  @override
  Widget build(BuildContext context) {
    final offline = sync.error != null;
    final color = offline ? const Color(0xFF9A3412) : AppColors.mutedForeground;
    final when = syncedAtText(syncedAt, DateTime.now());
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          Text(
            count == 1 ? '1 producto' : '$count productos',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  offline ? Icons.cloud_off_outlined : Icons.cloud_done_outlined,
                  size: 16,
                  color: color,
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    offline ? 'Sin conexión · datos de $when' : 'Actualizado $when',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, color: color),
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

/// "13:05" today, "24/12 13:05" any other day.
String syncedAtText(DateTime at, DateTime now) =>
    DateFormat(DateUtils.isSameDay(at, now) ? 'HH:mm' : 'dd/MM HH:mm').format(at);

class _NoResults extends StatelessWidget {
  const _NoResults({required this.empty, required this.onClear});

  /// The POS itself has no products yet.
  final bool empty;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => empty
      ? const EmptyState(
          icon: Icons.inventory_2_outlined,
          title: 'Aún no hay productos',
          text: 'El administrador los registra en el POS web.',
        )
      : EmptyState(
          icon: Icons.search_off,
          title: 'Sin resultados',
          text: 'Prueba con otra palabra o quita los filtros.',
          action: TextButton(onPressed: onClear, child: const Text('Quitar filtros')),
        );
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap, this.icon});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : AppColors.accent;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.navy : Colors.white,
        shape: StadiumBorder(side: BorderSide(color: selected ? AppColors.navy : AppColors.border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                if (icon != null) ...[Icon(icon, size: 16, color: color), const SizedBox(width: 5)],
                Text(
                  label,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
