import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/page_bar.dart';
import '../../stock/domain/catalog.dart';
import '../../stock/presentation/catalog_controller.dart';
import '../../stock/presentation/product_image.dart';
import '../../stock/presentation/product_sheet.dart';
import '../../stock/presentation/stock_page.dart';
import '../../stock/presentation/stock_units.dart';
import '../domain/barcode_scan.dart';
import 'scan_feedback.dart';
import 'scanner_camera.dart';

/// Camera on top; below, the product just read with its stock and the ones
/// read before it.
class ScanPage extends ConsumerStatefulWidget {
  const ScanPage({super.key});

  @override
  ConsumerState<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends ConsumerState<ScanPage> {
  static const _keep = 20;

  final _filter = CameraReadFilter();
  final _clock = Stopwatch()..start();

  /// Codes read, the latest first. Looked up when drawn, so a product just
  /// created on the web appears as soon as it is downloaded.
  final _codes = <String>[];

  /// While the form of a new product is open the camera is let go: the form
  /// may need it for the photo.
  bool _registering = false;

  Future<void> _register(String code) async {
    setState(() => _registering = true);
    final registered = await context.push<bool>(
      Uri(path: AppRoutes.newProduct, queryParameters: {'code': code}).toString(),
    );
    if (!mounted) return;
    setState(() => _registering = false);
    if (registered ?? false) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Producto registrado')));
    }
  }

  void _onCode(String code) {
    if (!mounted || !_filter.accept(code, _clock.elapsed)) return;
    final found = ref.read(catalogProvider).value?.findByBarcode(code) != null;
    final feedback = ref.read(scanFeedbackProvider);
    found ? feedback.succeeded() : feedback.failed();
    if (!found) unawaited(ref.read(catalogSyncProvider.notifier).sync());
    setState(() {
      _codes
        ..remove(code)
        ..insert(0, code);
      if (_codes.length > _keep) _codes.removeLast();
    });
  }

  void _searchByHand() {
    final focus = ref.read(stockSearchFocusProvider);
    context.go(AppRoutes.home);
    WidgetsBinding.instance.addPostFrameCallback((_) => focus.requestFocus());
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider).value;
    final syncing = ref.watch(catalogSyncProvider.select((s) => s.syncing));

    return Scaffold(
      appBar: PageBar(
        icon: Icons.qr_code_2,
        title: 'Escanear',
        actions: [
          IconButton(
            tooltip: 'Buscar a mano',
            onPressed: _searchByHand,
            icon: const Icon(Icons.search),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 4,
            child: ColoredBox(
              color: Colors.black,
              child: _registering ? null : ref.watch(scannerCameraProvider)(_onCode),
            ),
          ),
          Expanded(
            flex: 6,
            child: SafeArea(
              top: false,
              child: _codes.isEmpty
                  ? EmptyState(
                      icon: Icons.qr_code_scanner,
                      title: 'Apunta al código de barras',
                      text: 'Verás el producto y cuánto queda en cada lugar.',
                      action: TextButton.icon(
                        onPressed: _searchByHand,
                        icon: const Icon(Icons.search),
                        label: const Text('Buscar a mano'),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        _CurrentRead(
                          code: _codes.first,
                          catalog: catalog,
                          syncing: syncing,
                          onRegister: _register,
                        ),
                        if (_codes.length > 1)
                          const Padding(
                            padding: EdgeInsets.fromLTRB(4, 20, 4, 4),
                            child: Text(
                              'Leídos antes',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                            ),
                          ),
                        for (final code in _codes.skip(1))
                          _PreviousRead(
                            code: code,
                            target: catalog?.findByBarcode(code),
                            onRegister: _register,
                          ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrentRead extends StatelessWidget {
  const _CurrentRead({
    required this.code,
    required this.catalog,
    required this.syncing,
    required this.onRegister,
  });

  final String code;
  final Catalog? catalog;
  final bool syncing;
  final ValueChanged<String> onRegister;

  @override
  Widget build(BuildContext context) {
    final catalog = this.catalog;
    final target = catalog?.findByBarcode(code);
    if (catalog == null || target == null) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.help_outline, color: AppColors.danger, size: 34),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        syncing ? 'Buscando en el POS…' : 'Código no registrado',
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                      ),
                      Text(code, style: const TextStyle(fontSize: 15)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: syncing ? null : () => onRegister(code),
              icon: const Icon(Icons.add),
              label: const Text('Registrar producto'),
            ),
          ],
        ),
      );
    }

    final (:product, :presentation) = target;
    return AppCard(
      onTap: () => showProductSheet(context, product.id),
      child: Column(
        children: [
          Row(
            children: [
              ProductThumbnail(product, size: 84),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 17,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      presentation == null
                          ? product.category.name
                          : '${presentation.name} de ${presentation.unitsTotal} und',
                      style: const TextStyle(fontSize: 14, color: AppColors.mutedForeground),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 22, color: AppColors.border),
          StockByPlace(product: product, places: catalog.places),
        ],
      ),
    );
  }
}

class _PreviousRead extends StatelessWidget {
  const _PreviousRead({required this.code, required this.target, required this.onRegister});

  final String code;
  final ScanTarget? target;
  final ValueChanged<String> onRegister;

  @override
  Widget build(BuildContext context) {
    final product = target?.product;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: product == null
          ? const SizedBox.square(
              dimension: 46,
              child: Icon(Icons.help_outline, color: AppColors.danger),
            )
          : ProductThumbnail(product, size: 46),
      title: Text(
        product?.name ?? 'Código no registrado',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(target?.presentation?.name ?? code),
      trailing: product == null ? const Text('Registrar') : null,
      onTap: () => product == null ? onRegister(code) : showProductSheet(context, product.id),
    );
  }
}
