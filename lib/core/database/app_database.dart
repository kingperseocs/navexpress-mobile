import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'app_database.g.dart';

/// The phone's own copy of what the POS knows, so the app keeps working
/// without a connection. Never holds keys, passwords or prices.

class LocationRows extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get kind => text()();

  /// The POS's order: the Almacén first.
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class ProductRows extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get barcode => text().nullable()();
  TextColumn get imageUrl => text().nullable()();
  IntColumn get categoryId => integer()();
  TextColumn get categoryName => text()();
  TextColumn get categoryIcon => text().nullable()();
  BoolColumn get tracksExpiry => boolean()();
  BoolColumn get trackStock => boolean()();
  IntColumn get minStock => integer()();
  IntColumn get criticalStock => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class PresentationRows extends Table {
  IntColumn get id => integer()();
  IntColumn get productId => integer()();
  TextColumn get name => text()();
  IntColumn get unitsTotal => integer()();
  TextColumn get barcode => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class StockRows extends Table {
  IntColumn get productId => integer()();
  IntColumn get locationId => integer()();
  IntColumn get units => integer()();

  @override
  Set<Column> get primaryKey => {productId, locationId};
}

/// Every active category, also those without products yet.
class CategoryRows extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  IntColumn get parentId => integer().nullable()();
  TextColumn get icon => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Who brings the goods. The contact and payment data stay in the POS.
class SupplierRows extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();

  /// Weekdays it delivers, 0 = Sunday: "1,4".
  TextColumn get deliveryDays => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A supplier's delivery being counted, saved at every change.
class ReceptionDraftRows extends Table {
  /// Also the uuid it is sent with.
  TextColumn get id => text()();
  IntColumn get userId => integer()();
  IntColumn get supplierId => integer()();
  TextColumn get note => text().withDefault(const Constant(''))();

  /// JSON list of what was counted.
  TextColumn get lines => text()();
  DateTimeColumn get startedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// What was recorded on the phone, in order, until the POS has it.
class OutboxRows extends Table {
  IntColumn get seq => integer().autoIncrement()();

  /// The POS recognises a repeated one, so sending again never duplicates.
  TextColumn get uuid => text().unique()();
  IntColumn get userId => integer()();
  TextColumn get kind => text()();
  TextColumn get title => text()();

  /// JSON exactly as it is sent.
  TextColumn get body => text()();

  /// JSON of what to show, though the catalog changes later.
  TextColumn get lines => text()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get status => text()();
  TextColumn get reason => text().nullable()();
  DateTimeColumn get sentAt => dateTime().nullable()();

  /// Whether the stock downloaded from the POS already counts it.
  BoolColumn get settled => boolean().withDefault(const Constant(false))();
}

/// One row: when the copy was last brought from the POS.
class CatalogSyncRows extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  DateTimeColumn get syncedAt => dateTime()();

  /// The POS's name for this copy, to ask only for changes.
  TextColumn get version => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    LocationRows,
    CategoryRows,
    ProductRows,
    PresentationRows,
    StockRows,
    SupplierRows,
    CatalogSyncRows,
    ReceptionDraftRows,
    OutboxRows,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'navexpress'));

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(categoryRows);
        // Without its row, the whole catalog is downloaded again.
        await m.deleteTable(catalogSyncRows.actualTableName);
        await m.createTable(catalogSyncRows);
      }
      if (from < 3) {
        await m.createTable(supplierRows);
        await m.createTable(receptionDraftRows);
        await m.createTable(outboxRows);
      }
    },
  );
}

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});
