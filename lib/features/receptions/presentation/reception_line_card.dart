import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../stock/presentation/product_image.dart';
import '../domain/reception.dart';

/// A product being counted: − / +, and its expiry date when it has one.
class ReceptionLineCard extends StatelessWidget {
  const ReceptionLineCard({
    super.key,
    required this.line,
    required this.latest,
    required this.showProblems,
    required this.onQuantity,
    required this.onTypeQuantity,
    required this.onExpiry,
    required this.onAddLot,
    required this.onRemove,
  });

  final CountedLine line;

  /// The last one counted.
  final bool latest;
  final bool showProblems;
  final ValueChanged<int> onQuantity;
  final VoidCallback onTypeQuantity;
  final VoidCallback onExpiry;

  /// Some of it came with another expiry date.
  final VoidCallback onAddLot;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final product = line.product;
    if (product == null || line.isGone) {
      return AppCard(
        padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: AppColors.danger),
            const SizedBox(width: 12),
            Expanded(child: Text('${product?.name ?? 'Un producto'} ya no está en el catálogo')),
            IconButton(tooltip: 'Quitar', onPressed: onRemove, icon: const Icon(Icons.close)),
          ],
        ),
      );
    }

    final quantity = line.line.quantity;
    return AppCard(
      highlighted: latest,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ProductThumbnail(product, size: 56),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      line.presentation == null
                          ? line.packName
                          : '${line.packName} = ${line.units} und',
                      style: const TextStyle(fontSize: 13, color: AppColors.mutedForeground),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              if (product.tracksExpiry)
                _ExpiryButton(
                  text: expiryText(line.line.expiresAt),
                  alert: showProblems && line.needsExpiry,
                  onTap: onExpiry,
                )
              else
                const SizedBox.shrink(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton.filledTonal(
                    tooltip: quantity == 1 ? 'Quitar' : 'Uno menos',
                    onPressed: () => onQuantity(quantity - 1),
                    icon: Icon(quantity == 1 ? Icons.delete_outline : Icons.remove),
                  ),
                  Semantics(
                    button: true,
                    label: 'Cantidad: $quantity. Toca para escribirla',
                    excludeSemantics: true,
                    child: InkWell(
                      onTap: onTypeQuantity,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 52, minHeight: 48),
                        alignment: Alignment.center,
                        child: Text(
                          '$quantity',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ),
                  IconButton.filled(
                    tooltip: 'Uno más',
                    onPressed: quantity >= ReceptionDraft.maxQuantity
                        ? null
                        : () => onQuantity(quantity + 1),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ],
          ),
          if (product.tracksExpiry && line.line.expiresAt != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onAddLot,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('También llegó con otra fecha'),
              ),
            ),
        ],
      ),
    );
  }
}

class _ExpiryButton extends StatelessWidget {
  const _ExpiryButton({required this.text, required this.alert, required this.onTap});

  final String? text;
  final bool alert;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onTap,
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, 44),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      foregroundColor: alert ? AppColors.danger : AppColors.accent,
      side: BorderSide(color: alert ? AppColors.danger : AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    icon: const Icon(Icons.event_outlined, size: 18),
    label: Text(text == null ? 'Vencimiento' : 'Vence $text'),
  );
}

/// For large counts, instead of pressing + many times.
class QuantityDialog extends StatefulWidget {
  const QuantityDialog({super.key, required this.initial});

  final int initial;

  @override
  State<QuantityDialog> createState() => _QuantityDialogState();
}

class _QuantityDialogState extends State<QuantityDialog> {
  late final _text = TextEditingController(text: '${widget.initial}')
    ..selection = TextSelection(baseOffset: 0, extentOffset: '${widget.initial}'.length);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _accept() {
    final quantity = int.tryParse(_text.text) ?? 0;
    if (quantity > 0) Navigator.pop(context, quantity);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('¿Cuántos llegaron?'),
    content: TextField(
      key: const Key('quantity'),
      controller: _text,
      autofocus: true,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter('${ReceptionDraft.maxQuantity}'.length),
      ],
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
      onSubmitted: (_) => _accept(),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
      TextButton(onPressed: _accept, child: const Text('Aceptar')),
    ],
  );
}

/// Totals and the main button, always in view.
class ReceptionBottomBar extends StatelessWidget {
  const ReceptionBottomBar({super.key, required this.count, required this.child});

  final ReceptionCount count;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final products = count.products;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${count.units} und',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      products == 1 ? '1 producto' : '$products productos',
                      style: const TextStyle(fontSize: 13, color: AppColors.mutedForeground),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(flex: 2, child: child),
            ],
          ),
        ),
      ),
    );
  }
}
