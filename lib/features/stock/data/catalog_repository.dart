import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/database/app_database.dart';
import '../../../core/text/normalize.dart';
import '../../outbox/domain/outbox_entry.dart';
import '../domain/catalog.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepository(ref.watch(databaseProvider)),
);

/// Reads and replaces the catalog kept on the phone.
class CatalogRepository {
  CatalogRepository(this._db);

  final AppDatabase _db;

  /// The saved catalog, again after every sync; null before the first one.
  /// Its stock counts what [userId] recorded and the POS doesn't have yet.
  Stream<Catalog?> watch({int? userId}) => _db
      .customSelect('SELECT 1', readsFrom: {_db.catalogSyncRows, _db.outboxRows})
      .watch()
      .asyncMap((_) => _load(userId));

  // In one transaction, so a sync can't land between two reads.
  Future<Catalog?> _load(int? userId) => _db.transaction(() async {
    final sync = await _db.select(_db.catalogSyncRows).getSingleOrNull();
    if (sync == null) return null;
    final places = await (_db.select(
      _db.locationRows,
    )..orderBy([(t) => OrderingTerm.asc(t.position)])).get();
    final products = await _db.select(_db.productRows).get();
    final presentations = await _db.select(_db.presentationRows).get();
    final categories = await _db.select(_db.categoryRows).get();
    final units = <int, Map<int, int>>{};
    for (final row in await _db.select(_db.stockRows).get()) {
      (units[row.productId] ??= {})[row.locationId] = row.units;
    }
    final suppliers = await _db.select(_db.supplierRows).get();

    final warehouse = places.where((p) => p.kind == PlaceKind.warehouse.name).firstOrNull;
    final pending = <int, int>{};
    if (userId != null && warehouse != null) {
      final rows =
          await (_db.select(_db.outboxRows)..where(
                (t) =>
                    t.userId.equals(userId) &
                    t.settled.equals(false) &
                    t.status.equals(OutboxStatus.rejected.name).not(),
              ))
              .get();
      for (final line in rows.expand((row) => OutboxLine.listFromJson(row.lines))) {
        pending.update(line.productId, (u) => u + line.units, ifAbsent: () => line.units);
        final here = units[line.productId] ??= {};
        here[warehouse.id] = (here[warehouse.id] ?? 0) + line.units;
      }
    }

    return Catalog(
      syncedAt: sync.syncedAt,
      allCategories: _grouped([
        for (final row in categories)
          Category(id: row.id, name: row.name, icon: row.icon, parentId: row.parentId),
      ]),
      suppliers: [
        for (final row in suppliers)
          Supplier(
            id: row.id,
            name: row.name,
            deliveryDays: [for (final day in row.deliveryDays.split(',')) ?int.tryParse(day)],
          ),
      ]..sort((a, b) => normalizeText(a.name).compareTo(normalizeText(b.name))),
      places: [
        for (final row in places)
          Place(id: row.id, name: row.name, kind: PlaceKind.values.byName(row.kind)),
      ],
      products: [
        for (final row in products)
          Product(
            id: row.id,
            name: row.name,
            barcode: row.barcode,
            imageUrl: row.imageUrl,
            category: Category(id: row.categoryId, name: row.categoryName, icon: row.categoryIcon),
            tracksExpiry: row.tracksExpiry,
            // Receiving a product starts its count, as in the POS.
            trackStock: row.trackStock || pending.containsKey(row.id),
            pendingUnits: pending[row.id] ?? 0,
            minStock: row.minStock,
            criticalStock: row.criticalStock,
            units: units[row.id] ?? const {},
          ),
      ]..sort((a, b) => normalizeText(a.name).compareTo(normalizeText(b.name))),
      presentations: [
        for (final row in presentations)
          Presentation(
            id: row.id,
            productId: row.productId,
            name: row.name,
            unitsTotal: row.unitsTotal,
            barcode: row.barcode,
          ),
      ],
    );
  });

  /// Swaps the whole copy for the POS's answer. All or nothing: an answer
  /// that can't be read throws before anything is deleted. [counted] are the
  /// outbox entries that had arrived before asking: their units are in it.
  Future<void> replace(
    Map<String, dynamic> json,
    DateTime syncedAt, {
    List<int> counted = const [],
  }) async {
    final locations = <LocationRow>[];
    for (final (i, l) in _list(json['locations']).indexed) {
      locations.add(
        LocationRow(
          id: l['id'] as int,
          name: l['name'] as String,
          kind: PlaceKind.values.byName(l['kind'] as String).name,
          position: i,
        ),
      );
    }
    final categories = [
      for (final c in _list(json['categories']))
        CategoryRow(
          id: c['id'] as int,
          name: c['name'] as String,
          parentId: c['parentId'] as int?,
          icon: c['icon'] as String?,
        ),
    ];
    final suppliers = [
      for (final s in _list(json['suppliers']))
        SupplierRow(
          id: s['id'] as int,
          name: s['name'] as String,
          deliveryDays: (s['deliveryDays'] as List<dynamic>).join(','),
        ),
    ];
    final version = json['version'] as String;
    final products = <ProductRow>[];
    final stock = <StockRow>[];
    for (final p in _list(json['products'])) {
      final id = p['id'] as int;
      products.add(
        ProductRow(
          id: id,
          name: p['name'] as String,
          barcode: p['barcode'] as String?,
          imageUrl: _absolute(p['imageUrl'] as String?),
          categoryId: p['categoryId'] as int,
          categoryName: p['categoryName'] as String,
          categoryIcon: p['categoryIcon'] as String?,
          tracksExpiry: p['tracksExpiry'] as bool,
          trackStock: p['trackStock'] as bool,
          minStock: p['minStock'] as int,
          criticalStock: p['criticalStock'] as int,
        ),
      );
      for (final s in _list(p['stock'])) {
        stock.add(
          StockRow(productId: id, locationId: s['locationId'] as int, units: s['units'] as int),
        );
      }
    }
    final presentations = [
      for (final p in _list(json['presentations']))
        PresentationRow(
          id: p['id'] as int,
          productId: p['productId'] as int,
          name: p['name'] as String,
          unitsTotal: p['unitsTotal'] as int,
          barcode: p['barcode'] as String?,
        ),
    ];

    await _db.transaction(() async {
      await _db.delete(_db.locationRows).go();
      await _db.delete(_db.categoryRows).go();
      await _db.delete(_db.productRows).go();
      await _db.delete(_db.presentationRows).go();
      await _db.delete(_db.stockRows).go();
      await _db.delete(_db.supplierRows).go();
      await _db.batch((batch) {
        batch
          ..insertAll(_db.locationRows, locations)
          ..insertAll(_db.categoryRows, categories)
          ..insertAll(_db.productRows, products)
          ..insertAll(_db.presentationRows, presentations)
          ..insertAll(_db.stockRows, stock)
          ..insertAll(_db.supplierRows, suppliers);
      });
      await _settle(counted);
      await _db
          .into(_db.catalogSyncRows)
          .insertOnConflictUpdate(CatalogSyncRow(id: 1, syncedAt: syncedAt, version: version));
    });
  }

  /// Which copy is saved; null before the first download.
  Future<String?> version() async =>
      (await _db.select(_db.catalogSyncRows).getSingleOrNull())?.version;

  /// The POS confirmed the saved copy is still the current one.
  Future<void> confirm(DateTime syncedAt, {List<int> counted = const []}) =>
      _db.transaction(() async {
        await _settle(counted);
        await _db
            .update(_db.catalogSyncRows)
            .write(CatalogSyncRowsCompanion(syncedAt: Value(syncedAt)));
      });

  /// Entries the POS has but the saved stock doesn't count yet.
  Future<List<int>> uncounted() async => [
    for (final row in await (_db.select(
      _db.outboxRows,
    )..where((t) => t.status.equals(OutboxStatus.sent.name) & t.settled.equals(false))).get())
      row.seq,
  ];

  Future<void> _settle(List<int> seqs) => (_db.update(
    _db.outboxRows,
  )..where((t) => t.seq.isIn(seqs))).write(const OutboxRowsCompanion(settled: Value(true)));

  // By name, each main category followed by its own.
  static List<Category> _grouped(List<Category> all) {
    all.sort((a, b) => normalizeText(a.name).compareTo(normalizeText(b.name)));
    final ids = {for (final c in all) c.id};
    return [
      for (final main in all)
        // A subcategory whose main one is inactive stands on its own.
        if (!ids.contains(main.parentId)) ...[
          main,
          for (final c in all)
            if (c.parentId == main.id) c,
        ],
    ];
  }

  static List<Map<String, dynamic>> _list(Object? value) =>
      (value as List<dynamic>).cast<Map<String, dynamic>>();

  static String? _absolute(String? url) =>
      url != null && url.startsWith('/') ? '${AppConfig.apiBaseUrl}$url' : url;
}
