import 'dart:math';

/// The stock traffic light, the same rule and words as the web
/// (src/domain/services/stock-alert.ts).
enum StockLevel {
  ok('Con stock'),
  low('Bajo'),
  critical('Por acabarse'),
  out('Agotado');

  const StockLevel(this.label);

  final String label;

  bool get isAlert => this != ok;

  static StockLevel of(int units, {required int minStock, required int criticalStock}) {
    if (units <= 0) return out;
    if (minStock <= 0) return ok;
    if (units <= min(criticalStock, minStock)) return critical;
    if (units <= minStock) return low;
    return ok;
  }
}
