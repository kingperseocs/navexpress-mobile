import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/page_bar.dart';
import '../../auth/presentation/session_controller.dart';
import '../../outbox/presentation/outbox_controller.dart';
import '../../stock/presentation/catalog_controller.dart';
import '../../stock/presentation/product_image.dart';
import '../data/reception_repository.dart';
import '../domain/reception.dart';
import 'reception_line_card.dart';

/// The last look before the goods enter the stock.
class ReceptionReviewPage extends ConsumerStatefulWidget {
  const ReceptionReviewPage(this.id, {super.key});

  final String id;

  @override
  ConsumerState<ReceptionReviewPage> createState() => _ReceptionReviewPageState();
}

class _ReceptionReviewPageState extends ConsumerState<ReceptionReviewPage> {
  bool _saving = false;

  Future<void> _save(ReceptionCount count) async {
    final user = ref.read(sessionProvider).user;
    if (user == null || _saving) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(receptionRepositoryProvider).finish(user.id, count.toOutbox(DateTime.now()));
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo guardar en el celular. Inténtalo de nuevo.')),
      );
      return;
    }
    if (!mounted) return;
    unawaited(ref.read(outboxSenderProvider.notifier).flush());
    messenger.showSnackBar(SnackBar(content: Text('Entrada de ${count.supplierName} guardada')));
    context.go(AppRoutes.outbox);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider).value;
    final draft = (ref.watch(receptionDraftsProvider).value ?? const [])
        .where((d) => d.id == widget.id)
        .firstOrNull;
    if (catalog == null || draft == null) {
      return const Scaffold(appBar: PageBar(title: 'Revisar entrada'));
    }
    final count = ReceptionCount(draft, catalog);
    final problem = count.problem;

    return Scaffold(
      appBar: PageBar(title: 'Revisar entrada', subtitle: count.supplierName),
      // Messages show above it, never over the button.
      bottomNavigationBar: ReceptionBottomBar(
        count: count,
        child: FilledButton(
          onPressed: problem != null || _saving ? null : () => _save(count),
          child: Text(_saving ? 'Guardando…' : 'Guardar entrada'),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    child: Column(
                      children: [
                        for (final (i, line) in count.lines.indexed) ...[
                          if (i > 0) const Divider(height: 1, color: AppColors.border),
                          _ReviewLine(line),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Nota (opcional)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    key: const Key('reception-note'),
                    initialValue: draft.note,
                    maxLength: 200,
                    minLines: 2,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: (note) => unawaited(
                      ref
                          .read(receptionRepositoryProvider)
                          .update(widget.id, (d) => d.copyWith(note: note)),
                    ),
                    decoration: const InputDecoration(hintText: 'Ej. Una caja llegó golpeada'),
                  ),
                  if (problem != null)
                    Text(problem, style: const TextStyle(fontSize: 14, color: AppColors.danger)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewLine extends StatelessWidget {
  const _ReviewLine(this.line);

  final CountedLine line;

  @override
  Widget build(BuildContext context) {
    final product = line.product;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          if (product != null) ...[ProductThumbnail(product, size: 46), const SizedBox(width: 12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product?.name ?? 'Producto retirado',
                  style: const TextStyle(fontSize: 15, height: 1.2, fontWeight: FontWeight.w600),
                ),
                if (line.detail.isNotEmpty)
                  Text(
                    line.detail,
                    style: const TextStyle(fontSize: 13, color: AppColors.mutedForeground),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${line.units} und',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
