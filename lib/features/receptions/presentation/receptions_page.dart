import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../core/text/normalize.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state.dart';
import '../../auth/presentation/session_controller.dart';
import '../../stock/domain/catalog.dart';
import '../../stock/presentation/catalog_controller.dart';
import '../../stock/presentation/catalog_missing.dart';
import '../../stock/presentation/stock_page.dart';
import '../data/reception_repository.dart';
import '../domain/reception.dart';
import 'supplier_avatar.dart';

/// "¿Quién llegó?": the deliveries being counted, those expected today and
/// every supplier.
class ReceptionsPage extends ConsumerStatefulWidget {
  const ReceptionsPage({super.key});

  @override
  ConsumerState<ReceptionsPage> createState() => _ReceptionsPageState();
}

class _ReceptionsPageState extends ConsumerState<ReceptionsPage> {
  final _search = TextEditingController();
  bool _starting = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _resume(ReceptionDraft draft) => context.push(AppRoutes.reception(draft.id));

  /// Opens the supplier's delivery, the one already started if there is one.
  Future<void> _open(Supplier supplier, List<ReceptionDraft> drafts) async {
    final started = drafts.where((d) => d.supplierId == supplier.id).firstOrNull;
    if (started != null) return _resume(started);
    final user = ref.read(sessionProvider).user;
    if (user == null || _starting) return;
    _starting = true;
    try {
      final id = await ref.read(receptionRepositoryProvider).start(user.id, supplier.id);
      if (mounted) context.push(AppRoutes.reception(id));
    } finally {
      _starting = false;
    }
  }

  Future<void> _discard(ReceptionCount count) async {
    final confirmed =
        count.lines.isEmpty ||
        await confirmDialog(
          context,
          title: '¿Descartar la entrada de ${count.supplierName}?',
          text: 'Se borra lo que contaste (${count.units} und). No entra nada a Almacén-Home.',
          cancel: 'Conservar',
          action: 'Descartar',
        );
    if (confirmed) await ref.read(receptionRepositoryProvider).discard(count.draft.id);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider).value;
    final drafts = ref.watch(receptionDraftsProvider).value ?? const [];
    if (catalog == null) return const CatalogMissing();
    if (catalog.suppliers.isEmpty) {
      return const EmptyState(
        icon: Icons.local_shipping_outlined,
        title: 'Aún no hay proveedores',
        text: 'El administrador los registra en el POS web.',
      );
    }

    final query = normalizeText(_search.text);
    final now = DateTime.now();
    final today = [
      if (query.isEmpty)
        for (final s in catalog.suppliers)
          if (s.deliversOn(now)) s,
    ];
    final others = [
      for (final s in catalog.suppliers)
        if (normalizeText(s.name).contains(query) && !today.contains(s)) s,
    ];
    Widget tile(Supplier supplier, {bool expected = false}) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        onTap: () => _open(supplier, drafts),
        child: Row(
          children: [
            SupplierAvatar(supplier),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    supplier.name,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  if (expected)
                    const Text(
                      'Reparte hoy',
                      style: TextStyle(fontSize: 13, color: AppColors.mutedForeground),
                    ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.mutedForeground),
          ],
        ),
      ),
    );

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      // The scanner button stands over the bar.
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
      children: [
        const Text(
          '¿Quién llegó?',
          style: TextStyle(fontFamily: headingFont, fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const Text(
          'Elige el proveedor y cuenta lo que trajo.',
          style: TextStyle(fontSize: 14, color: AppColors.mutedForeground),
        ),
        if (drafts.isNotEmpty) ...[
          const _Heading('En curso'),
          for (final draft in drafts)
            _DraftCard(
              count: ReceptionCount(draft, catalog),
              onTap: () => _resume(draft),
              onDiscard: _discard,
            ),
        ],
        const SizedBox(height: 16),
        TextField(
          key: const Key('supplier-search'),
          controller: _search,
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Buscar proveedor',
            prefixIcon: Icon(Icons.search),
            contentPadding: EdgeInsets.symmetric(vertical: 12),
          ),
        ),
        if (today.isNotEmpty) ...[
          const _Heading('Llegan hoy'),
          for (final supplier in today) tile(supplier, expected: true),
        ],
        if (others.isNotEmpty) ...[
          _Heading(today.isEmpty ? 'Proveedores' : 'Otros proveedores'),
          for (final supplier in others) tile(supplier),
        ],
        if (today.isEmpty && others.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Text(
              'Ningún proveedor coincide.\nPide al administrador que lo registre.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: AppColors.mutedForeground),
            ),
          ),
      ],
    );
  }
}

class _DraftCard extends StatelessWidget {
  const _DraftCard({required this.count, required this.onTap, required this.onDiscard});

  final ReceptionCount count;
  final VoidCallback onTap;
  final ValueChanged<ReceptionCount> onDiscard;

  @override
  Widget build(BuildContext context) {
    final products = count.products;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        highlighted: true,
        padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
        onTap: onTap,
        child: Row(
          children: [
            const Icon(Icons.local_shipping, color: AppColors.navy, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    count.supplierName,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${products == 1 ? '1 producto' : '$products productos'} · ${count.units} und'
                    ' · desde ${syncedAtText(count.draft.startedAt, DateTime.now())}',
                    style: const TextStyle(fontSize: 13, color: AppColors.mutedForeground),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Descartar entrada de ${count.supplierName}',
              onPressed: () => onDiscard(count),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 20, 2, 8),
    child: Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
  );
}
