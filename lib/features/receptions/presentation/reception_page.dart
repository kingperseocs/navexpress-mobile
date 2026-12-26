import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/page_bar.dart';
import '../../scanner/domain/barcode_scan.dart';
import '../../scanner/presentation/scan_feedback.dart';
import '../../scanner/presentation/scanner_camera.dart';
import '../../stock/presentation/catalog_controller.dart';
import '../data/reception_repository.dart';
import '../domain/reception.dart';
import 'product_picker.dart';
import 'reception_line_card.dart';

/// Counting a delivery: the camera on top, what was counted below. Each read
/// adds one.
class ReceptionPage extends ConsumerStatefulWidget {
  const ReceptionPage(this.id, {super.key});

  final String id;

  @override
  ConsumerState<ReceptionPage> createState() => _ReceptionPageState();
}

class _ReceptionPageState extends ConsumerState<ReceptionPage> {
  final _filter = CameraReadFilter();
  final _clock = Stopwatch()..start();
  final _scroll = ScrollController();

  /// Read but not in the catalog. Counted as soon as it is there.
  String? _unknown;

  /// Something is open over this screen: nothing must be counted, and the
  /// camera is let go.
  bool _away = false;

  /// Pressed "Revisar" with something missing: point it out.
  bool _showProblems = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<T?> _leave<T>(Future<T?> Function() open) async {
    setState(() => _away = true);
    final result = await open();
    if (mounted) setState(() => _away = false);
    return result;
  }

  void _tell(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _update(ReceptionDraft Function(ReceptionDraft) change) =>
      ref.read(receptionRepositoryProvider).update(widget.id, change);

  ReceptionDraft? get _draft => (ref.read(receptionDraftsProvider).value ?? const [])
      .where((d) => d.id == widget.id)
      .firstOrNull;

  void _onCode(String code) {
    if (!mounted || _away || !_filter.accept(code, _clock.elapsed)) return;
    if (_count(code)) return;
    ref.read(scanFeedbackProvider).failed();
    setState(() => _unknown = code);
    // It may have been registered on the web a moment ago.
    unawaited(ref.read(catalogSyncProvider.notifier).sync());
  }

  /// Adds one of what [code] stands for; false if it isn't in the catalog.
  bool _count(String code) {
    final target = ref.read(catalogProvider).value?.findByBarcode(code);
    if (target == null) return false;
    _add(target.product.id, target.presentation?.id, scanned: true);
    return true;
  }

  static const _full =
      'Una entrada lleva hasta ${ReceptionDraft.maxLines} líneas. Guarda esta y sigue en otra.';

  void _add(int productId, int? presentationId, {required bool scanned}) {
    final draft = _draft;
    if (draft == null) return;
    if (!draft.canAdd(productId, presentationId)) {
      ref.read(scanFeedbackProvider).failed();
      return _tell(_full);
    }
    if (scanned) ref.read(scanFeedbackProvider).succeeded();
    setState(() => _unknown = null);
    unawaited(_update((d) => d.add(productId, presentationId, scanned: scanned)));
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _pick() async {
    final picked = await _leave(() => showProductPicker(context));
    if (picked != null && mounted) {
      _add(picked.product.id, picked.presentation?.id, scanned: false);
    }
  }

  Future<void> _register(String code) => _leave(
    () => context.push<bool>(
      Uri(path: AppRoutes.newProduct, queryParameters: {'code': code}).toString(),
    ),
  );

  Future<void> _setQuantity(ReceptionLine line, int quantity) async {
    if (quantity >= 1) {
      return _update(
        (d) => d.change(line.key, (l) => l.copyWith(quantity: quantity, scanned: false)),
      );
    }
    await _remove(line);
  }

  Future<void> _remove(ReceptionLine line) async {
    final before = _draft?.lines;
    if (before == null) return;
    final at = before.indexWhere((l) => l.key == line.key);
    if (at < 0) return;
    await _update((d) => d.change(line.key, (_) => null));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Producto quitado'),
          persist: false,
          action: SnackBarAction(
            label: 'Deshacer',
            onPressed: () => unawaited(
              _update(
                (d) => d.lines.any((l) => l.key == line.key)
                    ? d
                    : d.copyWith(
                        lines: [...d.lines]..insert(at.clamp(0, d.lines.length), before[at]),
                      ),
              ),
            ),
          ),
        ),
      );
  }

  Future<void> _typeQuantity(ReceptionLine line) async {
    final quantity = await _leave(
      () => showDialog<int>(
        context: context,
        builder: (context) => QuantityDialog(initial: line.quantity),
      ),
    );
    if (quantity != null && mounted) await _setQuantity(line, quantity);
  }

  Future<void> _pickExpiry(ReceptionLine line) async {
    final now = DateUtils.dateOnly(DateTime.now());
    final current = DateTime.tryParse(line.expiresAt ?? '');
    final first = DateTime(now.year - 1);
    final last = DateTime(now.year + 15, 12, 31);
    final picked = await _leave(
      () => showDatePicker(
        context: context,
        helpText: 'Fecha de vencimiento',
        confirmText: 'Aceptar',
        initialDate: current == null || current.isBefore(first) || current.isAfter(last)
            ? now
            : current,
        firstDate: first,
        lastDate: last,
      ),
    );
    if (picked == null || !mounted) return;
    await _update((d) => d.setExpiry(line.key, picked.toIso8601String().substring(0, 10)));
    if (mounted && picked.isBefore(now)) _tell('Ojo: esa fecha ya pasó.');
  }

  /// Part of it came with another date: a line of its own, dated at once.
  Future<void> _addLot(ReceptionLine line) async {
    if ((_draft?.lines.length ?? 0) >= ReceptionDraft.maxLines) return _tell(_full);
    ReceptionLine? added;
    await _update((d) {
      final changed = d.addLot(line);
      added = changed.lines.first;
      return changed;
    });
    if (!mounted) return;
    if (_scroll.hasClients) _scroll.jumpTo(0);
    if (added case final added?) await _pickExpiry(added);
  }

  void _review(ReceptionCount count) {
    if (count.problem case final problem?) {
      setState(() => _showProblems = true);
      _tell(problem);
      return;
    }
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    unawaited(_leave(() => context.push<void>(AppRoutes.receptionReview(widget.id))));
  }

  @override
  Widget build(BuildContext context) {
    // The unknown product was registered, here or on the web: count it.
    ref.listen(catalogProvider, (_, _) {
      if (_unknown case final code?) _count(code);
    });
    final catalog = ref.watch(catalogProvider).value;
    final draft = (ref.watch(receptionDraftsProvider).value ?? const [])
        .where((d) => d.id == widget.id)
        .firstOrNull;
    if (catalog == null || draft == null) return const Scaffold(appBar: PageBar(title: 'Entrada'));

    final count = ReceptionCount(draft, catalog);
    final syncing = ref.watch(catalogSyncProvider.select((s) => s.syncing));
    return Scaffold(
      appBar: PageBar(
        title: count.supplierName,
        subtitle: 'Entrada a Almacén-Home',
        actions: [
          IconButton(tooltip: 'Buscar a mano', onPressed: _pick, icon: const Icon(Icons.search)),
          const SizedBox(width: 8),
        ],
      ),
      // Messages show above it, never over the button.
      bottomNavigationBar: ReceptionBottomBar(
        count: count,
        child: FilledButton(
          onPressed: count.lines.isEmpty ? null : () => _review(count),
          child: const Text('Revisar'),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: ColoredBox(
              color: Colors.black,
              child: _away ? const SizedBox.expand() : ref.watch(scannerCameraProvider)(_onCode),
            ),
          ),
          Expanded(
            flex: 6,
            child: count.lines.isEmpty && _unknown == null
                ? EmptyState(
                    icon: Icons.qr_code_scanner,
                    title: 'Escanea lo que llegó',
                    text: 'Cada lectura suma 1. Puedes leer la unidad o la caja.',
                    action: TextButton.icon(
                      onPressed: _pick,
                      icon: const Icon(Icons.search),
                      label: const Text('Buscar a mano'),
                    ),
                  )
                : ListView(
                    controller: _scroll,
                    padding: const EdgeInsets.all(12),
                    children: [
                      if (_unknown case final code?)
                        _UnknownCode(
                          code: code,
                          syncing: syncing,
                          onRegister: () => _register(code),
                          onDismiss: () => setState(() => _unknown = null),
                        ),
                      for (final (i, line) in count.lines.indexed)
                        Padding(
                          key: ValueKey(line.line.key),
                          padding: const EdgeInsets.only(bottom: 10),
                          child: ReceptionLineCard(
                            line: line,
                            latest: i == 0,
                            showProblems: _showProblems,
                            onQuantity: (quantity) => _setQuantity(line.line, quantity),
                            onTypeQuantity: () => _typeQuantity(line.line),
                            onExpiry: () => _pickExpiry(line.line),
                            onAddLot: () => _addLot(line.line),
                            onRemove: () => _remove(line.line),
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

class _UnknownCode extends StatelessWidget {
  const _UnknownCode({
    required this.code,
    required this.syncing,
    required this.onRegister,
    required this.onDismiss,
  });

  final String code;
  final bool syncing;
  final VoidCallback onRegister;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: AppCard(
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.help_outline, color: AppColors.danger, size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      syncing ? 'Buscando en el POS…' : 'Código no registrado',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    Text(code, style: const TextStyle(fontSize: 14)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Ignorar este código',
                onPressed: onDismiss,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton.icon(
              onPressed: syncing ? null : onRegister,
              icon: const Icon(Icons.add),
              label: const Text('Registrar producto'),
            ),
          ),
        ],
      ),
    ),
  );
}
