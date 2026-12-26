import 'package:intl/intl.dart';

import '../../outbox/domain/outbox_entry.dart';
import '../../stock/domain/catalog.dart';

/// One product counted, by the unit or by a presentation of it.
class ReceptionLine {
  const ReceptionLine({
    required this.productId,
    required this.presentationId,
    required this.quantity,
    required this.scanned,
    this.expiresAt,
  });

  final int productId;

  /// Null = by the unit.
  final int? presentationId;
  final int quantity;

  /// "2027-03-01".
  final String? expiresAt;

  /// False once any of it was picked or typed by hand.
  final bool scanned;

  bool isSame(int productId, int? presentationId) =>
      this.productId == productId && this.presentationId == presentationId;

  ReceptionLine copyWith({int? quantity, String? expiresAt, bool? scanned}) => ReceptionLine(
    productId: productId,
    presentationId: presentationId,
    quantity: quantity ?? this.quantity,
    expiresAt: expiresAt ?? this.expiresAt,
    scanned: scanned ?? this.scanned,
  );

  factory ReceptionLine.fromJson(Map<String, dynamic> json) => ReceptionLine(
    productId: json['productId'] as int,
    presentationId: json['presentationId'] as int?,
    quantity: json['quantity'] as int,
    expiresAt: json['expiresAt'] as String?,
    scanned: json['captureSource'] == 'scan',
  );

  /// As the POS expects it.
  Map<String, dynamic> toJson() => {
    'productId': productId,
    'presentationId': presentationId,
    'quantity': quantity,
    'expiresAt': expiresAt,
    'captureSource': scanned ? 'scan' : 'manual',
  };
}

/// A supplier's delivery while it is being counted.
class ReceptionDraft {
  const ReceptionDraft({
    required this.id,
    required this.supplierId,
    required this.startedAt,
    this.note = '',
    this.lines = const [],
  });

  /// The most products the POS takes at once.
  static const maxLines = 100;
  static const maxQuantity = 9999;

  final String id;
  final int supplierId;
  final DateTime startedAt;
  final String note;

  /// The last product counted first.
  final List<ReceptionLine> lines;

  ReceptionDraft copyWith({String? note, List<ReceptionLine>? lines}) => ReceptionDraft(
    id: id,
    supplierId: supplierId,
    startedAt: startedAt,
    note: note ?? this.note,
    lines: lines ?? this.lines,
  );

  bool canAdd(int productId, int? presentationId) =>
      lines.length < maxLines || lines.any((l) => l.isSame(productId, presentationId));

  /// One more of it, moved to the top.
  ReceptionDraft add(int productId, int? presentationId, {required bool scanned}) {
    if (!canAdd(productId, presentationId)) return this;
    final current = lines.where((l) => l.isSame(productId, presentationId)).firstOrNull;
    return copyWith(
      lines: [
        current == null
            ? ReceptionLine(
                productId: productId,
                presentationId: presentationId,
                quantity: 1,
                scanned: scanned,
              )
            : current.copyWith(
                quantity: (current.quantity + 1).clamp(1, maxQuantity),
                scanned: current.scanned && scanned,
              ),
        for (final line in lines)
          if (!line.isSame(productId, presentationId)) line,
      ],
    );
  }

  /// Changes one line, or takes it out when [change] gives null.
  ReceptionDraft change(ReceptionLine target, ReceptionLine? Function(ReceptionLine) change) =>
      copyWith(
        lines: [
          for (final line in lines)
            if (line.isSame(target.productId, target.presentationId)) ?change(line) else line,
        ],
      );
}

/// A line with what the catalog knows about it.
class CountedLine {
  CountedLine(this.line, Catalog catalog)
    : product = catalog.product(line.productId),
      presentation = switch (line.presentationId) {
        null => null,
        final id => catalog.presentation(id),
      };

  final ReceptionLine line;
  final Product? product;
  final Presentation? presentation;

  /// The product or its box was taken out of the POS meanwhile.
  bool get isGone => product == null || (line.presentationId != null && presentation == null);

  bool get needsExpiry => (product?.tracksExpiry ?? false) && line.expiresAt == null;

  int get units => line.quantity * (presentation?.unitsTotal ?? 1);

  /// "Caja de 24" or "Unidad".
  String get packName => switch (presentation) {
    null => 'Unidad',
    final p => '${p.name} de ${p.unitsTotal}',
  };

  /// "2 × Caja de 24 · vence 01/03/2027".
  String get detail => [
    if (presentation != null) '${line.quantity} × $packName',
    if (expiryText(line.expiresAt) case final text?) 'vence $text',
  ].join(' · ');
}

/// "01/03/2027".
String? expiryText(String? expiresAt) =>
    expiresAt == null ? null : DateFormat('dd/MM/yyyy').format(DateTime.parse(expiresAt));

/// The whole count, ready to review.
class ReceptionCount {
  ReceptionCount(this.draft, Catalog catalog)
    : supplier = catalog.supplier(draft.supplierId),
      lines = [for (final line in draft.lines) CountedLine(line, catalog)];

  final ReceptionDraft draft;
  final Supplier? supplier;
  final List<CountedLine> lines;

  String get supplierName => supplier?.name ?? 'Proveedor';

  int get units => lines.fold(0, (sum, line) => sum + line.units);

  /// The same one by the unit and in a box is one product.
  int get products => {for (final line in draft.lines) line.productId}.length;

  /// What has to be fixed before saving; null when it is ready.
  String? get problem {
    if (lines.isEmpty) return 'Escanea al menos un producto.';
    if (supplier == null) return 'Este proveedor ya no está activo en el POS.';
    if (lines.any((l) => l.isGone)) {
      return 'Quita los productos que ya no están en el catálogo.';
    }
    final missing = lines.where((l) => l.needsExpiry).toList();
    return switch (missing.length) {
      0 => null,
      1 => 'Falta el vencimiento de ${missing.single.product!.name}.',
      final n => 'Falta el vencimiento de $n productos.',
    };
  }

  /// To keep it until the POS has it.
  OutboxEntry toOutbox(DateTime countedAt) => OutboxEntry(
    uuid: draft.id,
    kind: OutboxKind.reception,
    title: supplierName,
    body: {
      'uuid': draft.id,
      'countedAt': countedAt.toUtc().toIso8601String(),
      'reception': {
        'supplierId': draft.supplierId,
        'note': draft.note.trim(),
        'lines': [for (final line in draft.lines) line.toJson()],
      },
    },
    lines: [
      for (final line in lines)
        OutboxLine(
          productId: line.line.productId,
          name: line.product?.name ?? 'Producto',
          detail: line.detail,
          units: line.units,
        ),
    ],
    createdAt: countedAt,
    status: OutboxStatus.pending,
  );
}
