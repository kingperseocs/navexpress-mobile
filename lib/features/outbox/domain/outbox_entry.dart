import 'dart:convert';

/// What can be recorded without connection.
enum OutboxKind {
  reception('Entrada', '/receptions');

  const OutboxKind(this.label, this.path);

  final String label;

  /// Where the POS receives it.
  final String path;
}

enum OutboxStatus {
  pending('Pendiente'),
  sent('Enviado'),

  /// The POS refused it, and says why.
  rejected('Por revisar');

  const OutboxStatus(this.label);

  final String label;
}

class OutboxLine {
  const OutboxLine({
    required this.productId,
    required this.name,
    required this.detail,
    required this.units,
  });

  final int productId;
  final String name;

  /// "2 × Caja de 24 · vence 01/03/2027"; empty when counted by the unit.
  final String detail;
  final int units;

  static List<OutboxLine> listFromJson(String json) => [
    for (final line in (jsonDecode(json) as List<dynamic>).cast<Map<String, dynamic>>())
      OutboxLine(
        productId: line['productId'] as int,
        name: line['name'] as String,
        detail: line['detail'] as String,
        units: line['units'] as int,
      ),
  ];

  static String listToJson(List<OutboxLine> lines) => jsonEncode([
    for (final line in lines)
      {'productId': line.productId, 'name': line.name, 'detail': line.detail, 'units': line.units},
  ]);
}

/// Something recorded on the phone, on its way to the POS.
class OutboxEntry {
  const OutboxEntry({
    required this.uuid,
    required this.kind,
    required this.title,
    required this.body,
    required this.lines,
    required this.createdAt,
    required this.status,
    this.reason,
    this.sentAt,
  });

  final String uuid;
  final OutboxKind kind;

  /// The supplier, for an entrada.
  final String title;
  final Map<String, dynamic> body;
  final List<OutboxLine> lines;
  final DateTime createdAt;
  final OutboxStatus status;
  final String? reason;
  final DateTime? sentAt;

  int get products => {for (final line in lines) line.productId}.length;

  int get units => lines.fold(0, (sum, line) => sum + line.units);
}
