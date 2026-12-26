import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:navexpress_mobile/core/database/app_database.dart';
import 'package:navexpress_mobile/features/stock/data/catalog_repository.dart';
import 'package:navexpress_mobile/features/stock/domain/stock_level.dart';

import 'support/fake_pos.dart';

void main() {
  late AppDatabase database;
  late CatalogRepository repository;
  final at = DateTime(2026, 12, 25, 13, 5);

  setUp(() {
    database = memoryDatabase();
    repository = CatalogRepository(database);
  });
  tearDown(() => database.close());

  test('levels follow the same rule as the web', () {
    StockLevel level(int units, [int min = 10, int critical = 5]) =>
        StockLevel.of(units, minStock: min, criticalStock: critical);
    expect(level(11), StockLevel.ok);
    expect(level(10), StockLevel.low);
    expect(level(5), StockLevel.critical);
    expect(level(0), StockLevel.out);
    expect(level(-2), StockLevel.out);
    expect(level(1, 0), StockLevel.ok);
    expect(level(3, 4, 9), StockLevel.critical);
  });

  test('a phone with the first version of the database downloads again', () async {
    final old = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute(
            'CREATE TABLE catalog_sync_rows (id INTEGER NOT NULL DEFAULT 1, '
            'synced_at INTEGER NOT NULL, PRIMARY KEY (id))',
          )
          ..execute('CREATE TABLE location_rows (id INTEGER NOT NULL PRIMARY KEY)')
          ..execute('INSERT INTO catalog_sync_rows VALUES (1, 1)')
          ..execute('PRAGMA user_version = 1'),
      ),
    );
    addTearDown(old.close);
    final repository = CatalogRepository(old);
    expect(await repository.version(), isNull);
    expect(await old.select(old.categoryRows).get(), isEmpty);
  });

  test('lists each main category followed by its own', () async {
    await repository.replace(stockJson(sampleProducts), at);
    final catalog = (await repository.watch().first)!;
    expect(catalog.allCategories.map((c) => c.name), ['Bebidas', 'Aguas', 'Snacks', 'Chocolates']);
  });

  test('confirming the copy only changes its date', () async {
    await repository.replace(stockJson(sampleProducts), at);
    final later = at.add(const Duration(hours: 1));
    await repository.confirm(later);
    final catalog = (await repository.watch().first)!;
    expect(catalog.syncedAt, later);
    expect(await repository.version(), 'v1');
    expect(catalog.products, hasLength(4));
  });

  test('there is no catalog before the first download', () async {
    expect(await repository.watch().first, isNull);
  });

  test('keeps the whole catalog and finds products by code', () async {
    await repository.replace(stockJson(sampleProducts), at);
    final catalog = (await repository.watch().first)!;

    expect(catalog.syncedAt, at);
    expect(catalog.places.map((p) => p.name), ['Almacén-Home', 'Corpac-Hco', 'Máquina 1']);
    expect(catalog.products.map((p) => p.id), [2, 4, 3, 1], reason: 'by name');
    final unit = catalog.findByBarcode('7750885004138')!;
    expect(unit.product.units, {1: 48, 2: 8, 3: 3});
    expect(unit.presentation, isNull);
    expect(catalog.findByBarcode('17750885004135')!.presentation!.unitsTotal, 24);
    expect(catalog.findByBarcode('999'), isNull);
  });

  test('a UPC-A code is found with or without its leading 0', () async {
    await repository.replace(
      stockJson([
        productJson(1, 'Corto', barcode: '036000291452'),
        productJson(2, 'Largo', barcode: '0012345678905'),
      ]),
      at,
    );
    final catalog = (await repository.watch().first)!;
    expect(catalog.findByBarcode('0036000291452')!.product.id, 1);
    expect(catalog.findByBarcode('012345678905')!.product.id, 2);
  });

  test('a new download replaces everything, products removed included', () async {
    await repository.replace(stockJson(sampleProducts), at);
    await repository.replace(stockJson([productJson(1, 'Inca Kola', warehouse: 50)]), at);
    final catalog = (await repository.watch().first)!;
    expect(catalog.products.single.units[1], 50);
  });

  test('an answer that cannot be read leaves the saved copy as it was', () async {
    await repository.replace(stockJson(sampleProducts), at);
    final broken = stockJson([
      productJson(1, 'Nuevo'),
      {...productJson(2, 'Roto'), 'minStock': 'x'},
    ]);
    await expectLater(repository.replace(broken, at), throwsA(isA<TypeError>()));
    expect((await repository.watch().first)!.products, hasLength(4));
  });

  test('what is running low ignores products never counted and machines', () async {
    await repository.replace(stockJson(sampleProducts), at);
    final catalog = (await repository.watch().first)!;
    expect(catalog.products.where(catalog.isRunningLow).map((p) => p.id), [3, 1]);
  });

  test('searches without accents, by any word, category or code', () async {
    await repository.replace(stockJson(sampleProducts), at);
    final products = (await repository.watch().first)!.products;
    List<int> search(String text) => [
      for (final p in products)
        if (p.matches(text)) p.id,
    ];
    expect(search('cafe'), [4]);
    expect(search('500 INCA'), [1]);
    expect(search('galletas'), [3]);
    expect(search('7750885'), [1]);
    expect(search('  '), hasLength(4));
  });
}
