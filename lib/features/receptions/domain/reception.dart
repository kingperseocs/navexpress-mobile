import 'package:intl/intl.dart';

import '../../outbox/domain/outbox_entry.dart';
import '../../stock/domain/catalog.dart';

/// What tells a line apart: product, presentation and lot.
typedef LineKey = (int, int?, int);

/// One product counted, by the unit or by a presentation of it. The same one
/// with another expiry date is another line, with its own [lot].
class ReceptionLine {
  const ReceptionLine({
    required this.productId,
    required this.presentationId,
    required this.quantity,
    required this.scanned,
    this.expiresAt,
    this.lot = 0,
  });

  final int productId;

  /// Null = by the unit.
  final int? presentationId;
  final int quantity;

  /// "2027-03-01".
  final String? expiresAt;

  /// False once any of it was picked or typed by hand.
  final bool scanned;

  /// 0 for the first date of a product, then 1, 2…
  final int lot;

  LineKey get key => (productId, presentationId, lot);

  bool isSame(int productId, int? presentationId) =>
      this.productId == productId && this.presentationId == presentationId;

  ReceptionLine copyWith({int? quantity, String? expiresAt, bool? scanned}) => ReceptionLine(
    productId: productId,
    presentationId: presentationId,
    quantity: quantity ?? this.quantity,
    expiresAt: expiresAt ?? this.expiresAt,
    scanned: scanned ?? this.scanned,
    lot: lot,
  );

  static List<ReceptionLine> listFromJson(List<dynamic> json) {
    final lines = <ReceptionLine>[];
    for (final item in json.cast<Map<String, dynamic>>()) {
      final line = ReceptionLine._fromJson(item, 0);
      // As sent to the POS they carry no lot: numbered again.
      final lot =
          item['lot'] as int? ??
          lines.where((l) => l.isSame(line.productId, line.presentationId)).length;
      lines.add(ReceptionLine._fromJson(item, lot));
    }
    return lines;
  }

  factory ReceptionLine._fromJson(Map<String, dynamic> json, int lot) => ReceptionLine(
    lot: lot,
    productId: json['productId'] as int,
    presentationId: json['presentationId'] as int?,
    quantity: json['quantity'] as int,
    expiresAt: json['expiresAt'] as String?,
    scanned: json['captureSource'] == 'scan',
  );

  /// To keep it on the phone.
  Map<String, dynamic> toJson() => {...toPosJson(), 'lot': lot};

  /// As the POS expects it: it refuses anything else.
  Map<String, dynamic> toPosJson() => {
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

  /// One more of it, moved to the top. With several dates, it goes to the
  /// one counted last.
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
          if (line != current) line,
      ],
    );
  }

  /// Some of [line] came with another expiry date: one more line of it.
  ReceptionDraft addLot(ReceptionLine line) {
    if (lines.length >= maxLines) return this;
    final same = lines.where((l) => l.isSame(line.productId, line.presentationId));
    return copyWith(
      lines: [
        ReceptionLine(
          productId: line.productId,
          presentationId: line.presentationId,
          quantity: 1,
          scanned: false,
          lot: same.fold(-1, (max, l) => l.lot > max ? l.lot : max) + 1,
        ),
        ...lines,
      ],
    );
  }

  /// Dates a line; if another of the same product has that date they become
  /// one.
  ReceptionDraft setExpiry(LineKey key, String expiresAt) {
    final line = lines.where((l) => l.key == key).firstOrNull;
    if (line == null) return this;
    final twin = lines
        .where(
          (l) =>
              l.key != key &&
              l.isSame(line.productId, line.presentationId) &&
              l.expiresAt == expiresAt,
        )
        .firstOrNull;
    final dated = line.copyWith(
      expiresAt: expiresAt,
      quantity: (line.quantity + (twin?.quantity ?? 0)).clamp(1, maxQuantity),
      scanned: line.scanned && (twin?.scanned ?? true),
    );
    return copyWith(
      lines: [
        for (final l in lines)
          if (l != twin) l.key == key ? dated : l,
      ],
    );
  }

  /// Changes one line, or takes it out when [change] gives null.
  ReceptionDraft change(LineKey key, ReceptionLine? Function(ReceptionLine) change) => copyWith(
    lines: [
      for (final line in lines)
        if (line.key == key) ?change(line) else line,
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
        'lines': [for (final line in draft.lines) line.toPosJson()],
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
