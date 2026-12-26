import '../../../core/text/normalize.dart';
import 'stock_level.dart';

enum PlaceKind { warehouse, store, vending }

class Place {
  const Place({required this.id, required this.name, required this.kind});

  final int id;
  final String name;
  final PlaceKind kind;

  /// The minimum and critical levels are about the Almacén and the Tienda;
  /// a vending machine only holds a few units of each product.
  bool get hasLevels => kind != PlaceKind.vending;
}

class Category {
  const Category({required this.id, required this.name, this.icon, this.parentId});

  final int id;
  final String name;
  final String? icon;

  /// The main category it belongs to, if it is a subcategory.
  final int? parentId;
}

/// Who brings the goods.
class Supplier {
  const Supplier({required this.id, required this.name, required this.deliveryDays});

  final int id;
  final String name;

  /// 0 = Sunday … 6 = Saturday.
  final List<int> deliveryDays;

  bool deliversOn(DateTime day) => deliveryDays.contains(day.weekday % 7);
}

class Product {
  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.trackStock,
    required this.tracksExpiry,
    required this.minStock,
    required this.criticalStock,
    required this.units,
    this.pendingUnits = 0,
    this.barcode,
    this.imageUrl,
  });

  final int id;
  final String name;
  final Category category;
  final String? barcode;
  final String? imageUrl;
  final bool tracksExpiry;

  /// False until it is counted for the first time: its 0 means "unknown".
  final bool trackStock;
  final int minStock;
  final int criticalStock;

  /// Units by place id, with what this person recorded and isn't sent yet.
  final Map<int, int> units;

  /// How many of those units the POS doesn't know about yet.
  final int pendingUnits;

  late final String _searchText = normalizeText('$name ${category.name} ${barcode ?? ''}');

  int unitsAt(Place place) => units[place.id] ?? 0;

  StockLevel levelAt(Place place) =>
      StockLevel.of(unitsAt(place), minStock: minStock, criticalStock: criticalStock);

  /// Whether every word typed is in the name, category or barcode.
  bool matches(String query) =>
      normalizeText(query).split(' ').every((word) => _searchText.contains(word));
}

/// A box or display of a product.
class Presentation {
  const Presentation({
    required this.id,
    required this.productId,
    required this.name,
    required this.unitsTotal,
    this.barcode,
  });

  final int id;
  final int productId;
  final String name;
  final int unitsTotal;
  final String? barcode;
}

/// What a scanned code stands for: the unit, or a [presentation] of it.
typedef ScanTarget = ({Product product, Presentation? presentation});

/// The phone's copy of the POS catalog, as it was at [syncedAt].
class Catalog {
  Catalog({
    required this.places,
    required this.products,
    required this.presentations,
    required this.allCategories,
    required this.suppliers,
    required this.syncedAt,
  });

  final List<Place> places;
  final List<Product> products;
  final List<Presentation> presentations;

  /// Every active category, each main one followed by its subcategories.
  final List<Category> allCategories;

  /// By name.
  final List<Supplier> suppliers;
  final DateTime syncedAt;

  late final Map<int, Product> _byId = {for (final p in products) p.id: p};

  // Units go last so they win over an old duplicated code, as on the web.
  late final Map<String, ScanTarget> _byBarcode = {
    for (final p in presentations)
      if ((p.barcode, _byId[p.productId]) case (final code?, final product?))
        code: (product: product, presentation: p),
    for (final p in products) ?p.barcode: (product: p, presentation: null),
  };

  /// The ones with products, to filter by.
  late final List<Category> categories = {
    for (final p in products) p.category.id: p.category,
  }.values.toList()..sort((a, b) => normalizeText(a.name).compareTo(normalizeText(b.name)));

  late final List<Place> placesWithLevels = [
    for (final place in places)
      if (place.hasLevels) place,
  ];

  Product? product(int id) => _byId[id];

  late final Map<int, Supplier> _suppliersById = {for (final s in suppliers) s.id: s};

  Supplier? supplier(int id) => _suppliersById[id];

  late final Map<int, Presentation> _presentationsById = {for (final p in presentations) p.id: p};

  Presentation? presentation(int id) => _presentationsById[id];

  List<Presentation> presentationsOf(int productId) => [
    for (final p in presentations)
      if (p.productId == productId) p,
  ];

  /// A UPC-A code is an EAN-13 that starts with 0: some readers hand over
  /// the 0 and some don't.
  ScanTarget? findByBarcode(String code) =>
      _byBarcode[code] ??
      switch (code.length) {
        12 => _byBarcode['0$code'],
        13 when code.startsWith('0') => _byBarcode[code.substring(1)],
        _ => null,
      };

  bool isRunningLow(Product product) =>
      product.trackStock && placesWithLevels.any((place) => product.levelAt(place).isAlert);
}
