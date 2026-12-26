// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LocationRowsTable extends LocationRows with TableInfo<$LocationRowsTable, LocationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocationRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta('position');
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, kind, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'location_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(_kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocationRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      kind: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $LocationRowsTable createAlias(String alias) {
    return $LocationRowsTable(attachedDatabase, alias);
  }
}

class LocationRow extends DataClass implements Insertable<LocationRow> {
  final int id;
  final String name;
  final String kind;

  /// The POS's order: the Almacén first.
  final int position;
  const LocationRow({
    required this.id,
    required this.name,
    required this.kind,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['kind'] = Variable<String>(kind);
    map['position'] = Variable<int>(position);
    return map;
  }

  LocationRowsCompanion toCompanion(bool nullToAbsent) {
    return LocationRowsCompanion(
      id: Value(id),
      name: Value(name),
      kind: Value(kind),
      position: Value(position),
    );
  }

  factory LocationRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocationRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<String>(json['kind']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(kind),
      'position': serializer.toJson<int>(position),
    };
  }

  LocationRow copyWith({int? id, String? name, String? kind, int? position}) => LocationRow(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    position: position ?? this.position,
  );
  LocationRow copyWithCompanion(LocationRowsCompanion data) {
    return LocationRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocationRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, kind, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocationRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.position == this.position);
}

class LocationRowsCompanion extends UpdateCompanion<LocationRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> kind;
  final Value<int> position;
  const LocationRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.position = const Value.absent(),
  });
  LocationRowsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String kind,
    required int position,
  }) : name = Value(name),
       kind = Value(kind),
       position = Value(position);
  static Insertable<LocationRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<int>? position,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (position != null) 'position': position,
    });
  }

  LocationRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? kind,
    Value<int>? position,
  }) {
    return LocationRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      position: position ?? this.position,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocationRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }
}

class $CategoryRowsTable extends CategoryRows with TableInfo<$CategoryRowsTable, CategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoryRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta('parentId');
  @override
  late final GeneratedColumn<int> parentId = GeneratedColumn<int>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, parentId, icon];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'category_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(_iconMeta, icon.isAcceptableOrUnknown(data['icon']!, _iconMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parent_id'],
      ),
      icon: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}icon']),
    );
  }

  @override
  $CategoryRowsTable createAlias(String alias) {
    return $CategoryRowsTable(attachedDatabase, alias);
  }
}

class CategoryRow extends DataClass implements Insertable<CategoryRow> {
  final int id;
  final String name;
  final int? parentId;
  final String? icon;
  const CategoryRow({required this.id, required this.name, this.parentId, this.icon});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<int>(parentId);
    }
    if (!nullToAbsent || icon != null) {
      map['icon'] = Variable<String>(icon);
    }
    return map;
  }

  CategoryRowsCompanion toCompanion(bool nullToAbsent) {
    return CategoryRowsCompanion(
      id: Value(id),
      name: Value(name),
      parentId: parentId == null && nullToAbsent ? const Value.absent() : Value(parentId),
      icon: icon == null && nullToAbsent ? const Value.absent() : Value(icon),
    );
  }

  factory CategoryRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      parentId: serializer.fromJson<int?>(json['parentId']),
      icon: serializer.fromJson<String?>(json['icon']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'parentId': serializer.toJson<int?>(parentId),
      'icon': serializer.toJson<String?>(icon),
    };
  }

  CategoryRow copyWith({
    int? id,
    String? name,
    Value<int?> parentId = const Value.absent(),
    Value<String?> icon = const Value.absent(),
  }) => CategoryRow(
    id: id ?? this.id,
    name: name ?? this.name,
    parentId: parentId.present ? parentId.value : this.parentId,
    icon: icon.present ? icon.value : this.icon,
  );
  CategoryRow copyWithCompanion(CategoryRowsCompanion data) {
    return CategoryRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      icon: data.icon.present ? data.icon.value : this.icon,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('parentId: $parentId, ')
          ..write('icon: $icon')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, parentId, icon);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.parentId == this.parentId &&
          other.icon == this.icon);
}

class CategoryRowsCompanion extends UpdateCompanion<CategoryRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<int?> parentId;
  final Value<String?> icon;
  const CategoryRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.parentId = const Value.absent(),
    this.icon = const Value.absent(),
  });
  CategoryRowsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.parentId = const Value.absent(),
    this.icon = const Value.absent(),
  }) : name = Value(name);
  static Insertable<CategoryRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? parentId,
    Expression<String>? icon,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (parentId != null) 'parent_id': parentId,
      if (icon != null) 'icon': icon,
    });
  }

  CategoryRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int?>? parentId,
    Value<String?>? icon,
  }) {
    return CategoryRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      parentId: parentId ?? this.parentId,
      icon: icon ?? this.icon,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<int>(parentId.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('parentId: $parentId, ')
          ..write('icon: $icon')
          ..write(')'))
        .toString();
  }
}

class $ProductRowsTable extends ProductRows with TableInfo<$ProductRowsTable, ProductRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta('barcode');
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta('imageUrl');
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryNameMeta = const VerificationMeta('categoryName');
  @override
  late final GeneratedColumn<String> categoryName = GeneratedColumn<String>(
    'category_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIconMeta = const VerificationMeta('categoryIcon');
  @override
  late final GeneratedColumn<String> categoryIcon = GeneratedColumn<String>(
    'category_icon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tracksExpiryMeta = const VerificationMeta('tracksExpiry');
  @override
  late final GeneratedColumn<bool> tracksExpiry = GeneratedColumn<bool>(
    'tracks_expiry',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("tracks_expiry" IN (0, 1))'),
  );
  static const VerificationMeta _trackStockMeta = const VerificationMeta('trackStock');
  @override
  late final GeneratedColumn<bool> trackStock = GeneratedColumn<bool>(
    'track_stock',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("track_stock" IN (0, 1))'),
  );
  static const VerificationMeta _minStockMeta = const VerificationMeta('minStock');
  @override
  late final GeneratedColumn<int> minStock = GeneratedColumn<int>(
    'min_stock',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _criticalStockMeta = const VerificationMeta('criticalStock');
  @override
  late final GeneratedColumn<int> criticalStock = GeneratedColumn<int>(
    'critical_stock',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    barcode,
    imageUrl,
    categoryId,
    categoryName,
    categoryIcon,
    tracksExpiry,
    trackStock,
    minStock,
    criticalStock,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('barcode')) {
      context.handle(_barcodeMeta, barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta));
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('category_name')) {
      context.handle(
        _categoryNameMeta,
        categoryName.isAcceptableOrUnknown(data['category_name']!, _categoryNameMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryNameMeta);
    }
    if (data.containsKey('category_icon')) {
      context.handle(
        _categoryIconMeta,
        categoryIcon.isAcceptableOrUnknown(data['category_icon']!, _categoryIconMeta),
      );
    }
    if (data.containsKey('tracks_expiry')) {
      context.handle(
        _tracksExpiryMeta,
        tracksExpiry.isAcceptableOrUnknown(data['tracks_expiry']!, _tracksExpiryMeta),
      );
    } else if (isInserting) {
      context.missing(_tracksExpiryMeta);
    }
    if (data.containsKey('track_stock')) {
      context.handle(
        _trackStockMeta,
        trackStock.isAcceptableOrUnknown(data['track_stock']!, _trackStockMeta),
      );
    } else if (isInserting) {
      context.missing(_trackStockMeta);
    }
    if (data.containsKey('min_stock')) {
      context.handle(
        _minStockMeta,
        minStock.isAcceptableOrUnknown(data['min_stock']!, _minStockMeta),
      );
    } else if (isInserting) {
      context.missing(_minStockMeta);
    }
    if (data.containsKey('critical_stock')) {
      context.handle(
        _criticalStockMeta,
        criticalStock.isAcceptableOrUnknown(data['critical_stock']!, _criticalStockMeta),
      );
    } else if (isInserting) {
      context.missing(_criticalStockMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      categoryName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_name'],
      )!,
      categoryIcon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_icon'],
      ),
      tracksExpiry: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tracks_expiry'],
      )!,
      trackStock: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}track_stock'],
      )!,
      minStock: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_stock'],
      )!,
      criticalStock: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}critical_stock'],
      )!,
    );
  }

  @override
  $ProductRowsTable createAlias(String alias) {
    return $ProductRowsTable(attachedDatabase, alias);
  }
}

class ProductRow extends DataClass implements Insertable<ProductRow> {
  final int id;
  final String name;
  final String? barcode;
  final String? imageUrl;
  final int categoryId;
  final String categoryName;
  final String? categoryIcon;
  final bool tracksExpiry;
  final bool trackStock;
  final int minStock;
  final int criticalStock;
  const ProductRow({
    required this.id,
    required this.name,
    this.barcode,
    this.imageUrl,
    required this.categoryId,
    required this.categoryName,
    this.categoryIcon,
    required this.tracksExpiry,
    required this.trackStock,
    required this.minStock,
    required this.criticalStock,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    map['category_id'] = Variable<int>(categoryId);
    map['category_name'] = Variable<String>(categoryName);
    if (!nullToAbsent || categoryIcon != null) {
      map['category_icon'] = Variable<String>(categoryIcon);
    }
    map['tracks_expiry'] = Variable<bool>(tracksExpiry);
    map['track_stock'] = Variable<bool>(trackStock);
    map['min_stock'] = Variable<int>(minStock);
    map['critical_stock'] = Variable<int>(criticalStock);
    return map;
  }

  ProductRowsCompanion toCompanion(bool nullToAbsent) {
    return ProductRowsCompanion(
      id: Value(id),
      name: Value(name),
      barcode: barcode == null && nullToAbsent ? const Value.absent() : Value(barcode),
      imageUrl: imageUrl == null && nullToAbsent ? const Value.absent() : Value(imageUrl),
      categoryId: Value(categoryId),
      categoryName: Value(categoryName),
      categoryIcon: categoryIcon == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryIcon),
      tracksExpiry: Value(tracksExpiry),
      trackStock: Value(trackStock),
      minStock: Value(minStock),
      criticalStock: Value(criticalStock),
    );
  }

  factory ProductRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      categoryName: serializer.fromJson<String>(json['categoryName']),
      categoryIcon: serializer.fromJson<String?>(json['categoryIcon']),
      tracksExpiry: serializer.fromJson<bool>(json['tracksExpiry']),
      trackStock: serializer.fromJson<bool>(json['trackStock']),
      minStock: serializer.fromJson<int>(json['minStock']),
      criticalStock: serializer.fromJson<int>(json['criticalStock']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'barcode': serializer.toJson<String?>(barcode),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'categoryId': serializer.toJson<int>(categoryId),
      'categoryName': serializer.toJson<String>(categoryName),
      'categoryIcon': serializer.toJson<String?>(categoryIcon),
      'tracksExpiry': serializer.toJson<bool>(tracksExpiry),
      'trackStock': serializer.toJson<bool>(trackStock),
      'minStock': serializer.toJson<int>(minStock),
      'criticalStock': serializer.toJson<int>(criticalStock),
    };
  }

  ProductRow copyWith({
    int? id,
    String? name,
    Value<String?> barcode = const Value.absent(),
    Value<String?> imageUrl = const Value.absent(),
    int? categoryId,
    String? categoryName,
    Value<String?> categoryIcon = const Value.absent(),
    bool? tracksExpiry,
    bool? trackStock,
    int? minStock,
    int? criticalStock,
  }) => ProductRow(
    id: id ?? this.id,
    name: name ?? this.name,
    barcode: barcode.present ? barcode.value : this.barcode,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    categoryId: categoryId ?? this.categoryId,
    categoryName: categoryName ?? this.categoryName,
    categoryIcon: categoryIcon.present ? categoryIcon.value : this.categoryIcon,
    tracksExpiry: tracksExpiry ?? this.tracksExpiry,
    trackStock: trackStock ?? this.trackStock,
    minStock: minStock ?? this.minStock,
    criticalStock: criticalStock ?? this.criticalStock,
  );
  ProductRow copyWithCompanion(ProductRowsCompanion data) {
    return ProductRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      categoryId: data.categoryId.present ? data.categoryId.value : this.categoryId,
      categoryName: data.categoryName.present ? data.categoryName.value : this.categoryName,
      categoryIcon: data.categoryIcon.present ? data.categoryIcon.value : this.categoryIcon,
      tracksExpiry: data.tracksExpiry.present ? data.tracksExpiry.value : this.tracksExpiry,
      trackStock: data.trackStock.present ? data.trackStock.value : this.trackStock,
      minStock: data.minStock.present ? data.minStock.value : this.minStock,
      criticalStock: data.criticalStock.present ? data.criticalStock.value : this.criticalStock,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('barcode: $barcode, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryName: $categoryName, ')
          ..write('categoryIcon: $categoryIcon, ')
          ..write('tracksExpiry: $tracksExpiry, ')
          ..write('trackStock: $trackStock, ')
          ..write('minStock: $minStock, ')
          ..write('criticalStock: $criticalStock')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    barcode,
    imageUrl,
    categoryId,
    categoryName,
    categoryIcon,
    tracksExpiry,
    trackStock,
    minStock,
    criticalStock,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.barcode == this.barcode &&
          other.imageUrl == this.imageUrl &&
          other.categoryId == this.categoryId &&
          other.categoryName == this.categoryName &&
          other.categoryIcon == this.categoryIcon &&
          other.tracksExpiry == this.tracksExpiry &&
          other.trackStock == this.trackStock &&
          other.minStock == this.minStock &&
          other.criticalStock == this.criticalStock);
}

class ProductRowsCompanion extends UpdateCompanion<ProductRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> barcode;
  final Value<String?> imageUrl;
  final Value<int> categoryId;
  final Value<String> categoryName;
  final Value<String?> categoryIcon;
  final Value<bool> tracksExpiry;
  final Value<bool> trackStock;
  final Value<int> minStock;
  final Value<int> criticalStock;
  const ProductRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.barcode = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.categoryName = const Value.absent(),
    this.categoryIcon = const Value.absent(),
    this.tracksExpiry = const Value.absent(),
    this.trackStock = const Value.absent(),
    this.minStock = const Value.absent(),
    this.criticalStock = const Value.absent(),
  });
  ProductRowsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.barcode = const Value.absent(),
    this.imageUrl = const Value.absent(),
    required int categoryId,
    required String categoryName,
    this.categoryIcon = const Value.absent(),
    required bool tracksExpiry,
    required bool trackStock,
    required int minStock,
    required int criticalStock,
  }) : name = Value(name),
       categoryId = Value(categoryId),
       categoryName = Value(categoryName),
       tracksExpiry = Value(tracksExpiry),
       trackStock = Value(trackStock),
       minStock = Value(minStock),
       criticalStock = Value(criticalStock);
  static Insertable<ProductRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? barcode,
    Expression<String>? imageUrl,
    Expression<int>? categoryId,
    Expression<String>? categoryName,
    Expression<String>? categoryIcon,
    Expression<bool>? tracksExpiry,
    Expression<bool>? trackStock,
    Expression<int>? minStock,
    Expression<int>? criticalStock,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (barcode != null) 'barcode': barcode,
      if (imageUrl != null) 'image_url': imageUrl,
      if (categoryId != null) 'category_id': categoryId,
      if (categoryName != null) 'category_name': categoryName,
      if (categoryIcon != null) 'category_icon': categoryIcon,
      if (tracksExpiry != null) 'tracks_expiry': tracksExpiry,
      if (trackStock != null) 'track_stock': trackStock,
      if (minStock != null) 'min_stock': minStock,
      if (criticalStock != null) 'critical_stock': criticalStock,
    });
  }

  ProductRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? barcode,
    Value<String?>? imageUrl,
    Value<int>? categoryId,
    Value<String>? categoryName,
    Value<String?>? categoryIcon,
    Value<bool>? tracksExpiry,
    Value<bool>? trackStock,
    Value<int>? minStock,
    Value<int>? criticalStock,
  }) {
    return ProductRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      barcode: barcode ?? this.barcode,
      imageUrl: imageUrl ?? this.imageUrl,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      tracksExpiry: tracksExpiry ?? this.tracksExpiry,
      trackStock: trackStock ?? this.trackStock,
      minStock: minStock ?? this.minStock,
      criticalStock: criticalStock ?? this.criticalStock,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (categoryName.present) {
      map['category_name'] = Variable<String>(categoryName.value);
    }
    if (categoryIcon.present) {
      map['category_icon'] = Variable<String>(categoryIcon.value);
    }
    if (tracksExpiry.present) {
      map['tracks_expiry'] = Variable<bool>(tracksExpiry.value);
    }
    if (trackStock.present) {
      map['track_stock'] = Variable<bool>(trackStock.value);
    }
    if (minStock.present) {
      map['min_stock'] = Variable<int>(minStock.value);
    }
    if (criticalStock.present) {
      map['critical_stock'] = Variable<int>(criticalStock.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('barcode: $barcode, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryName: $categoryName, ')
          ..write('categoryIcon: $categoryIcon, ')
          ..write('tracksExpiry: $tracksExpiry, ')
          ..write('trackStock: $trackStock, ')
          ..write('minStock: $minStock, ')
          ..write('criticalStock: $criticalStock')
          ..write(')'))
        .toString();
  }
}

class $PresentationRowsTable extends PresentationRows
    with TableInfo<$PresentationRowsTable, PresentationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PresentationRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta('productId');
  @override
  late final GeneratedColumn<int> productId = GeneratedColumn<int>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitsTotalMeta = const VerificationMeta('unitsTotal');
  @override
  late final GeneratedColumn<int> unitsTotal = GeneratedColumn<int>(
    'units_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta('barcode');
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, productId, name, unitsTotal, barcode];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'presentation_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<PresentationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('units_total')) {
      context.handle(
        _unitsTotalMeta,
        unitsTotal.isAcceptableOrUnknown(data['units_total']!, _unitsTotalMeta),
      );
    } else if (isInserting) {
      context.missing(_unitsTotalMeta);
    }
    if (data.containsKey('barcode')) {
      context.handle(_barcodeMeta, barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PresentationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PresentationRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_id'],
      )!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      unitsTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}units_total'],
      )!,
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
    );
  }

  @override
  $PresentationRowsTable createAlias(String alias) {
    return $PresentationRowsTable(attachedDatabase, alias);
  }
}

class PresentationRow extends DataClass implements Insertable<PresentationRow> {
  final int id;
  final int productId;
  final String name;
  final int unitsTotal;
  final String? barcode;
  const PresentationRow({
    required this.id,
    required this.productId,
    required this.name,
    required this.unitsTotal,
    this.barcode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['product_id'] = Variable<int>(productId);
    map['name'] = Variable<String>(name);
    map['units_total'] = Variable<int>(unitsTotal);
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    return map;
  }

  PresentationRowsCompanion toCompanion(bool nullToAbsent) {
    return PresentationRowsCompanion(
      id: Value(id),
      productId: Value(productId),
      name: Value(name),
      unitsTotal: Value(unitsTotal),
      barcode: barcode == null && nullToAbsent ? const Value.absent() : Value(barcode),
    );
  }

  factory PresentationRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PresentationRow(
      id: serializer.fromJson<int>(json['id']),
      productId: serializer.fromJson<int>(json['productId']),
      name: serializer.fromJson<String>(json['name']),
      unitsTotal: serializer.fromJson<int>(json['unitsTotal']),
      barcode: serializer.fromJson<String?>(json['barcode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'productId': serializer.toJson<int>(productId),
      'name': serializer.toJson<String>(name),
      'unitsTotal': serializer.toJson<int>(unitsTotal),
      'barcode': serializer.toJson<String?>(barcode),
    };
  }

  PresentationRow copyWith({
    int? id,
    int? productId,
    String? name,
    int? unitsTotal,
    Value<String?> barcode = const Value.absent(),
  }) => PresentationRow(
    id: id ?? this.id,
    productId: productId ?? this.productId,
    name: name ?? this.name,
    unitsTotal: unitsTotal ?? this.unitsTotal,
    barcode: barcode.present ? barcode.value : this.barcode,
  );
  PresentationRow copyWithCompanion(PresentationRowsCompanion data) {
    return PresentationRow(
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      name: data.name.present ? data.name.value : this.name,
      unitsTotal: data.unitsTotal.present ? data.unitsTotal.value : this.unitsTotal,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PresentationRow(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('name: $name, ')
          ..write('unitsTotal: $unitsTotal, ')
          ..write('barcode: $barcode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, productId, name, unitsTotal, barcode);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PresentationRow &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.name == this.name &&
          other.unitsTotal == this.unitsTotal &&
          other.barcode == this.barcode);
}

class PresentationRowsCompanion extends UpdateCompanion<PresentationRow> {
  final Value<int> id;
  final Value<int> productId;
  final Value<String> name;
  final Value<int> unitsTotal;
  final Value<String?> barcode;
  const PresentationRowsCompanion({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.name = const Value.absent(),
    this.unitsTotal = const Value.absent(),
    this.barcode = const Value.absent(),
  });
  PresentationRowsCompanion.insert({
    this.id = const Value.absent(),
    required int productId,
    required String name,
    required int unitsTotal,
    this.barcode = const Value.absent(),
  }) : productId = Value(productId),
       name = Value(name),
       unitsTotal = Value(unitsTotal);
  static Insertable<PresentationRow> custom({
    Expression<int>? id,
    Expression<int>? productId,
    Expression<String>? name,
    Expression<int>? unitsTotal,
    Expression<String>? barcode,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (name != null) 'name': name,
      if (unitsTotal != null) 'units_total': unitsTotal,
      if (barcode != null) 'barcode': barcode,
    });
  }

  PresentationRowsCompanion copyWith({
    Value<int>? id,
    Value<int>? productId,
    Value<String>? name,
    Value<int>? unitsTotal,
    Value<String?>? barcode,
  }) {
    return PresentationRowsCompanion(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      unitsTotal: unitsTotal ?? this.unitsTotal,
      barcode: barcode ?? this.barcode,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<int>(productId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (unitsTotal.present) {
      map['units_total'] = Variable<int>(unitsTotal.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PresentationRowsCompanion(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('name: $name, ')
          ..write('unitsTotal: $unitsTotal, ')
          ..write('barcode: $barcode')
          ..write(')'))
        .toString();
  }
}

class $StockRowsTable extends StockRows with TableInfo<$StockRowsTable, StockRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _productIdMeta = const VerificationMeta('productId');
  @override
  late final GeneratedColumn<int> productId = GeneratedColumn<int>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationIdMeta = const VerificationMeta('locationId');
  @override
  late final GeneratedColumn<int> locationId = GeneratedColumn<int>(
    'location_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitsMeta = const VerificationMeta('units');
  @override
  late final GeneratedColumn<int> units = GeneratedColumn<int>(
    'units',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [productId, locationId, units];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_rows';
  @override
  VerificationContext validateIntegrity(Insertable<StockRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_locationIdMeta);
    }
    if (data.containsKey('units')) {
      context.handle(_unitsMeta, units.isAcceptableOrUnknown(data['units']!, _unitsMeta));
    } else if (isInserting) {
      context.missing(_unitsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {productId, locationId};
  @override
  StockRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockRow(
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_id'],
      )!,
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}location_id'],
      )!,
      units: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}units'])!,
    );
  }

  @override
  $StockRowsTable createAlias(String alias) {
    return $StockRowsTable(attachedDatabase, alias);
  }
}

class StockRow extends DataClass implements Insertable<StockRow> {
  final int productId;
  final int locationId;
  final int units;
  const StockRow({required this.productId, required this.locationId, required this.units});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['product_id'] = Variable<int>(productId);
    map['location_id'] = Variable<int>(locationId);
    map['units'] = Variable<int>(units);
    return map;
  }

  StockRowsCompanion toCompanion(bool nullToAbsent) {
    return StockRowsCompanion(
      productId: Value(productId),
      locationId: Value(locationId),
      units: Value(units),
    );
  }

  factory StockRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockRow(
      productId: serializer.fromJson<int>(json['productId']),
      locationId: serializer.fromJson<int>(json['locationId']),
      units: serializer.fromJson<int>(json['units']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'productId': serializer.toJson<int>(productId),
      'locationId': serializer.toJson<int>(locationId),
      'units': serializer.toJson<int>(units),
    };
  }

  StockRow copyWith({int? productId, int? locationId, int? units}) => StockRow(
    productId: productId ?? this.productId,
    locationId: locationId ?? this.locationId,
    units: units ?? this.units,
  );
  StockRow copyWithCompanion(StockRowsCompanion data) {
    return StockRow(
      productId: data.productId.present ? data.productId.value : this.productId,
      locationId: data.locationId.present ? data.locationId.value : this.locationId,
      units: data.units.present ? data.units.value : this.units,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockRow(')
          ..write('productId: $productId, ')
          ..write('locationId: $locationId, ')
          ..write('units: $units')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(productId, locationId, units);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockRow &&
          other.productId == this.productId &&
          other.locationId == this.locationId &&
          other.units == this.units);
}

class StockRowsCompanion extends UpdateCompanion<StockRow> {
  final Value<int> productId;
  final Value<int> locationId;
  final Value<int> units;
  final Value<int> rowid;
  const StockRowsCompanion({
    this.productId = const Value.absent(),
    this.locationId = const Value.absent(),
    this.units = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StockRowsCompanion.insert({
    required int productId,
    required int locationId,
    required int units,
    this.rowid = const Value.absent(),
  }) : productId = Value(productId),
       locationId = Value(locationId),
       units = Value(units);
  static Insertable<StockRow> custom({
    Expression<int>? productId,
    Expression<int>? locationId,
    Expression<int>? units,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (productId != null) 'product_id': productId,
      if (locationId != null) 'location_id': locationId,
      if (units != null) 'units': units,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StockRowsCompanion copyWith({
    Value<int>? productId,
    Value<int>? locationId,
    Value<int>? units,
    Value<int>? rowid,
  }) {
    return StockRowsCompanion(
      productId: productId ?? this.productId,
      locationId: locationId ?? this.locationId,
      units: units ?? this.units,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (productId.present) {
      map['product_id'] = Variable<int>(productId.value);
    }
    if (locationId.present) {
      map['location_id'] = Variable<int>(locationId.value);
    }
    if (units.present) {
      map['units'] = Variable<int>(units.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockRowsCompanion(')
          ..write('productId: $productId, ')
          ..write('locationId: $locationId, ')
          ..write('units: $units, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SupplierRowsTable extends SupplierRows with TableInfo<$SupplierRowsTable, SupplierRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SupplierRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deliveryDaysMeta = const VerificationMeta('deliveryDays');
  @override
  late final GeneratedColumn<String> deliveryDays = GeneratedColumn<String>(
    'delivery_days',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, deliveryDays];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'supplier_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<SupplierRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('delivery_days')) {
      context.handle(
        _deliveryDaysMeta,
        deliveryDays.isAcceptableOrUnknown(data['delivery_days']!, _deliveryDaysMeta),
      );
    } else if (isInserting) {
      context.missing(_deliveryDaysMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SupplierRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SupplierRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      deliveryDays: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}delivery_days'],
      )!,
    );
  }

  @override
  $SupplierRowsTable createAlias(String alias) {
    return $SupplierRowsTable(attachedDatabase, alias);
  }
}

class SupplierRow extends DataClass implements Insertable<SupplierRow> {
  final int id;
  final String name;

  /// Weekdays it delivers, 0 = Sunday: "1,4".
  final String deliveryDays;
  const SupplierRow({required this.id, required this.name, required this.deliveryDays});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['delivery_days'] = Variable<String>(deliveryDays);
    return map;
  }

  SupplierRowsCompanion toCompanion(bool nullToAbsent) {
    return SupplierRowsCompanion(
      id: Value(id),
      name: Value(name),
      deliveryDays: Value(deliveryDays),
    );
  }

  factory SupplierRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SupplierRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      deliveryDays: serializer.fromJson<String>(json['deliveryDays']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'deliveryDays': serializer.toJson<String>(deliveryDays),
    };
  }

  SupplierRow copyWith({int? id, String? name, String? deliveryDays}) => SupplierRow(
    id: id ?? this.id,
    name: name ?? this.name,
    deliveryDays: deliveryDays ?? this.deliveryDays,
  );
  SupplierRow copyWithCompanion(SupplierRowsCompanion data) {
    return SupplierRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      deliveryDays: data.deliveryDays.present ? data.deliveryDays.value : this.deliveryDays,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SupplierRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('deliveryDays: $deliveryDays')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, deliveryDays);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SupplierRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.deliveryDays == this.deliveryDays);
}

class SupplierRowsCompanion extends UpdateCompanion<SupplierRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> deliveryDays;
  const SupplierRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.deliveryDays = const Value.absent(),
  });
  SupplierRowsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String deliveryDays,
  }) : name = Value(name),
       deliveryDays = Value(deliveryDays);
  static Insertable<SupplierRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? deliveryDays,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (deliveryDays != null) 'delivery_days': deliveryDays,
    });
  }

  SupplierRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? deliveryDays,
  }) {
    return SupplierRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      deliveryDays: deliveryDays ?? this.deliveryDays,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (deliveryDays.present) {
      map['delivery_days'] = Variable<String>(deliveryDays.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SupplierRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('deliveryDays: $deliveryDays')
          ..write(')'))
        .toString();
  }
}

class $CatalogSyncRowsTable extends CatalogSyncRows
    with TableInfo<$CatalogSyncRowsTable, CatalogSyncRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CatalogSyncRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta('syncedAt');
  @override
  late final GeneratedColumn<DateTime> syncedAt = GeneratedColumn<DateTime>(
    'synced_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta('version');
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, syncedAt, version];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'catalog_sync_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<CatalogSyncRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_syncedAtMeta);
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta, version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CatalogSyncRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CatalogSyncRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
    );
  }

  @override
  $CatalogSyncRowsTable createAlias(String alias) {
    return $CatalogSyncRowsTable(attachedDatabase, alias);
  }
}

class CatalogSyncRow extends DataClass implements Insertable<CatalogSyncRow> {
  final int id;
  final DateTime syncedAt;

  /// The POS's name for this copy, to ask only for changes.
  final String version;
  const CatalogSyncRow({required this.id, required this.syncedAt, required this.version});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['synced_at'] = Variable<DateTime>(syncedAt);
    map['version'] = Variable<String>(version);
    return map;
  }

  CatalogSyncRowsCompanion toCompanion(bool nullToAbsent) {
    return CatalogSyncRowsCompanion(
      id: Value(id),
      syncedAt: Value(syncedAt),
      version: Value(version),
    );
  }

  factory CatalogSyncRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CatalogSyncRow(
      id: serializer.fromJson<int>(json['id']),
      syncedAt: serializer.fromJson<DateTime>(json['syncedAt']),
      version: serializer.fromJson<String>(json['version']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'syncedAt': serializer.toJson<DateTime>(syncedAt),
      'version': serializer.toJson<String>(version),
    };
  }

  CatalogSyncRow copyWith({int? id, DateTime? syncedAt, String? version}) => CatalogSyncRow(
    id: id ?? this.id,
    syncedAt: syncedAt ?? this.syncedAt,
    version: version ?? this.version,
  );
  CatalogSyncRow copyWithCompanion(CatalogSyncRowsCompanion data) {
    return CatalogSyncRow(
      id: data.id.present ? data.id.value : this.id,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
      version: data.version.present ? data.version.value : this.version,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CatalogSyncRow(')
          ..write('id: $id, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, syncedAt, version);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CatalogSyncRow &&
          other.id == this.id &&
          other.syncedAt == this.syncedAt &&
          other.version == this.version);
}

class CatalogSyncRowsCompanion extends UpdateCompanion<CatalogSyncRow> {
  final Value<int> id;
  final Value<DateTime> syncedAt;
  final Value<String> version;
  const CatalogSyncRowsCompanion({
    this.id = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.version = const Value.absent(),
  });
  CatalogSyncRowsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime syncedAt,
    required String version,
  }) : syncedAt = Value(syncedAt),
       version = Value(version);
  static Insertable<CatalogSyncRow> custom({
    Expression<int>? id,
    Expression<DateTime>? syncedAt,
    Expression<String>? version,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (version != null) 'version': version,
    });
  }

  CatalogSyncRowsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? syncedAt,
    Value<String>? version,
  }) {
    return CatalogSyncRowsCompanion(
      id: id ?? this.id,
      syncedAt: syncedAt ?? this.syncedAt,
      version: version ?? this.version,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<DateTime>(syncedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CatalogSyncRowsCompanion(')
          ..write('id: $id, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }
}

class $ReceptionDraftRowsTable extends ReceptionDraftRows
    with TableInfo<$ReceptionDraftRowsTable, ReceptionDraftRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReceptionDraftRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _supplierIdMeta = const VerificationMeta('supplierId');
  @override
  late final GeneratedColumn<int> supplierId = GeneratedColumn<int>(
    'supplier_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _linesMeta = const VerificationMeta('lines');
  @override
  late final GeneratedColumn<String> lines = GeneratedColumn<String>(
    'lines',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, userId, supplierId, note, lines, startedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reception_draft_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReceptionDraftRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta, userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('supplier_id')) {
      context.handle(
        _supplierIdMeta,
        supplierId.isAcceptableOrUnknown(data['supplier_id']!, _supplierIdMeta),
      );
    } else if (isInserting) {
      context.missing(_supplierIdMeta);
    }
    if (data.containsKey('note')) {
      context.handle(_noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('lines')) {
      context.handle(_linesMeta, lines.isAcceptableOrUnknown(data['lines']!, _linesMeta));
    } else if (isInserting) {
      context.missing(_linesMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReceptionDraftRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReceptionDraftRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      )!,
      supplierId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}supplier_id'],
      )!,
      note: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      lines: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lines'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
    );
  }

  @override
  $ReceptionDraftRowsTable createAlias(String alias) {
    return $ReceptionDraftRowsTable(attachedDatabase, alias);
  }
}

class ReceptionDraftRow extends DataClass implements Insertable<ReceptionDraftRow> {
  /// Also the uuid it is sent with.
  final String id;
  final int userId;
  final int supplierId;
  final String note;

  /// JSON list of what was counted.
  final String lines;
  final DateTime startedAt;
  const ReceptionDraftRow({
    required this.id,
    required this.userId,
    required this.supplierId,
    required this.note,
    required this.lines,
    required this.startedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<int>(userId);
    map['supplier_id'] = Variable<int>(supplierId);
    map['note'] = Variable<String>(note);
    map['lines'] = Variable<String>(lines);
    map['started_at'] = Variable<DateTime>(startedAt);
    return map;
  }

  ReceptionDraftRowsCompanion toCompanion(bool nullToAbsent) {
    return ReceptionDraftRowsCompanion(
      id: Value(id),
      userId: Value(userId),
      supplierId: Value(supplierId),
      note: Value(note),
      lines: Value(lines),
      startedAt: Value(startedAt),
    );
  }

  factory ReceptionDraftRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReceptionDraftRow(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<int>(json['userId']),
      supplierId: serializer.fromJson<int>(json['supplierId']),
      note: serializer.fromJson<String>(json['note']),
      lines: serializer.fromJson<String>(json['lines']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<int>(userId),
      'supplierId': serializer.toJson<int>(supplierId),
      'note': serializer.toJson<String>(note),
      'lines': serializer.toJson<String>(lines),
      'startedAt': serializer.toJson<DateTime>(startedAt),
    };
  }

  ReceptionDraftRow copyWith({
    String? id,
    int? userId,
    int? supplierId,
    String? note,
    String? lines,
    DateTime? startedAt,
  }) => ReceptionDraftRow(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    supplierId: supplierId ?? this.supplierId,
    note: note ?? this.note,
    lines: lines ?? this.lines,
    startedAt: startedAt ?? this.startedAt,
  );
  ReceptionDraftRow copyWithCompanion(ReceptionDraftRowsCompanion data) {
    return ReceptionDraftRow(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      supplierId: data.supplierId.present ? data.supplierId.value : this.supplierId,
      note: data.note.present ? data.note.value : this.note,
      lines: data.lines.present ? data.lines.value : this.lines,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReceptionDraftRow(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('supplierId: $supplierId, ')
          ..write('note: $note, ')
          ..write('lines: $lines, ')
          ..write('startedAt: $startedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, supplierId, note, lines, startedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReceptionDraftRow &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.supplierId == this.supplierId &&
          other.note == this.note &&
          other.lines == this.lines &&
          other.startedAt == this.startedAt);
}

class ReceptionDraftRowsCompanion extends UpdateCompanion<ReceptionDraftRow> {
  final Value<String> id;
  final Value<int> userId;
  final Value<int> supplierId;
  final Value<String> note;
  final Value<String> lines;
  final Value<DateTime> startedAt;
  final Value<int> rowid;
  const ReceptionDraftRowsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.supplierId = const Value.absent(),
    this.note = const Value.absent(),
    this.lines = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReceptionDraftRowsCompanion.insert({
    required String id,
    required int userId,
    required int supplierId,
    this.note = const Value.absent(),
    required String lines,
    required DateTime startedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       supplierId = Value(supplierId),
       lines = Value(lines),
       startedAt = Value(startedAt);
  static Insertable<ReceptionDraftRow> custom({
    Expression<String>? id,
    Expression<int>? userId,
    Expression<int>? supplierId,
    Expression<String>? note,
    Expression<String>? lines,
    Expression<DateTime>? startedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (supplierId != null) 'supplier_id': supplierId,
      if (note != null) 'note': note,
      if (lines != null) 'lines': lines,
      if (startedAt != null) 'started_at': startedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReceptionDraftRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? userId,
    Value<int>? supplierId,
    Value<String>? note,
    Value<String>? lines,
    Value<DateTime>? startedAt,
    Value<int>? rowid,
  }) {
    return ReceptionDraftRowsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      supplierId: supplierId ?? this.supplierId,
      note: note ?? this.note,
      lines: lines ?? this.lines,
      startedAt: startedAt ?? this.startedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (supplierId.present) {
      map['supplier_id'] = Variable<int>(supplierId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (lines.present) {
      map['lines'] = Variable<String>(lines.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReceptionDraftRowsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('supplierId: $supplierId, ')
          ..write('note: $note, ')
          ..write('lines: $lines, ')
          ..write('startedAt: $startedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxRowsTable extends OutboxRows with TableInfo<$OutboxRowsTable, OutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _linesMeta = const VerificationMeta('lines');
  @override
  late final GeneratedColumn<String> lines = GeneratedColumn<String>(
    'lines',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sentAtMeta = const VerificationMeta('sentAt');
  @override
  late final GeneratedColumn<DateTime> sentAt = GeneratedColumn<DateTime>(
    'sent_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _settledMeta = const VerificationMeta('settled');
  @override
  late final GeneratedColumn<bool> settled = GeneratedColumn<bool>(
    'settled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("settled" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    uuid,
    userId,
    kind,
    title,
    body,
    lines,
    createdAt,
    status,
    reason,
    sentAt,
    settled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(_seqMeta, seq.isAcceptableOrUnknown(data['seq']!, _seqMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(_uuidMeta, uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta));
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta, userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(_kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(_bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('lines')) {
      context.handle(_linesMeta, lines.isAcceptableOrUnknown(data['lines']!, _linesMeta));
    } else if (isInserting) {
      context.missing(_linesMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta, status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(_reasonMeta, reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta));
    }
    if (data.containsKey('sent_at')) {
      context.handle(_sentAtMeta, sentAt.isAcceptableOrUnknown(data['sent_at']!, _sentAtMeta));
    }
    if (data.containsKey('settled')) {
      context.handle(_settledMeta, settled.isAcceptableOrUnknown(data['settled']!, _settledMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  OutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxRow(
      seq: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}seq'])!,
      uuid: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}uuid'])!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}body'])!,
      lines: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lines'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      sentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}sent_at'],
      ),
      settled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}settled'],
      )!,
    );
  }

  @override
  $OutboxRowsTable createAlias(String alias) {
    return $OutboxRowsTable(attachedDatabase, alias);
  }
}

class OutboxRow extends DataClass implements Insertable<OutboxRow> {
  final int seq;

  /// The POS recognises a repeated one, so sending again never duplicates.
  final String uuid;
  final int userId;
  final String kind;
  final String title;

  /// JSON exactly as it is sent.
  final String body;

  /// JSON of what to show, though the catalog changes later.
  final String lines;
  final DateTime createdAt;
  final String status;
  final String? reason;
  final DateTime? sentAt;

  /// Whether the stock downloaded from the POS already counts it.
  final bool settled;
  const OutboxRow({
    required this.seq,
    required this.uuid,
    required this.userId,
    required this.kind,
    required this.title,
    required this.body,
    required this.lines,
    required this.createdAt,
    required this.status,
    this.reason,
    this.sentAt,
    required this.settled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['uuid'] = Variable<String>(uuid);
    map['user_id'] = Variable<int>(userId);
    map['kind'] = Variable<String>(kind);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['lines'] = Variable<String>(lines);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    if (!nullToAbsent || sentAt != null) {
      map['sent_at'] = Variable<DateTime>(sentAt);
    }
    map['settled'] = Variable<bool>(settled);
    return map;
  }

  OutboxRowsCompanion toCompanion(bool nullToAbsent) {
    return OutboxRowsCompanion(
      seq: Value(seq),
      uuid: Value(uuid),
      userId: Value(userId),
      kind: Value(kind),
      title: Value(title),
      body: Value(body),
      lines: Value(lines),
      createdAt: Value(createdAt),
      status: Value(status),
      reason: reason == null && nullToAbsent ? const Value.absent() : Value(reason),
      sentAt: sentAt == null && nullToAbsent ? const Value.absent() : Value(sentAt),
      settled: Value(settled),
    );
  }

  factory OutboxRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxRow(
      seq: serializer.fromJson<int>(json['seq']),
      uuid: serializer.fromJson<String>(json['uuid']),
      userId: serializer.fromJson<int>(json['userId']),
      kind: serializer.fromJson<String>(json['kind']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      lines: serializer.fromJson<String>(json['lines']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      status: serializer.fromJson<String>(json['status']),
      reason: serializer.fromJson<String?>(json['reason']),
      sentAt: serializer.fromJson<DateTime?>(json['sentAt']),
      settled: serializer.fromJson<bool>(json['settled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'uuid': serializer.toJson<String>(uuid),
      'userId': serializer.toJson<int>(userId),
      'kind': serializer.toJson<String>(kind),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'lines': serializer.toJson<String>(lines),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'status': serializer.toJson<String>(status),
      'reason': serializer.toJson<String?>(reason),
      'sentAt': serializer.toJson<DateTime?>(sentAt),
      'settled': serializer.toJson<bool>(settled),
    };
  }

  OutboxRow copyWith({
    int? seq,
    String? uuid,
    int? userId,
    String? kind,
    String? title,
    String? body,
    String? lines,
    DateTime? createdAt,
    String? status,
    Value<String?> reason = const Value.absent(),
    Value<DateTime?> sentAt = const Value.absent(),
    bool? settled,
  }) => OutboxRow(
    seq: seq ?? this.seq,
    uuid: uuid ?? this.uuid,
    userId: userId ?? this.userId,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    body: body ?? this.body,
    lines: lines ?? this.lines,
    createdAt: createdAt ?? this.createdAt,
    status: status ?? this.status,
    reason: reason.present ? reason.value : this.reason,
    sentAt: sentAt.present ? sentAt.value : this.sentAt,
    settled: settled ?? this.settled,
  );
  OutboxRow copyWithCompanion(OutboxRowsCompanion data) {
    return OutboxRow(
      seq: data.seq.present ? data.seq.value : this.seq,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      userId: data.userId.present ? data.userId.value : this.userId,
      kind: data.kind.present ? data.kind.value : this.kind,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      lines: data.lines.present ? data.lines.value : this.lines,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      status: data.status.present ? data.status.value : this.status,
      reason: data.reason.present ? data.reason.value : this.reason,
      sentAt: data.sentAt.present ? data.sentAt.value : this.sentAt,
      settled: data.settled.present ? data.settled.value : this.settled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRow(')
          ..write('seq: $seq, ')
          ..write('uuid: $uuid, ')
          ..write('userId: $userId, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('lines: $lines, ')
          ..write('createdAt: $createdAt, ')
          ..write('status: $status, ')
          ..write('reason: $reason, ')
          ..write('sentAt: $sentAt, ')
          ..write('settled: $settled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    seq,
    uuid,
    userId,
    kind,
    title,
    body,
    lines,
    createdAt,
    status,
    reason,
    sentAt,
    settled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxRow &&
          other.seq == this.seq &&
          other.uuid == this.uuid &&
          other.userId == this.userId &&
          other.kind == this.kind &&
          other.title == this.title &&
          other.body == this.body &&
          other.lines == this.lines &&
          other.createdAt == this.createdAt &&
          other.status == this.status &&
          other.reason == this.reason &&
          other.sentAt == this.sentAt &&
          other.settled == this.settled);
}

class OutboxRowsCompanion extends UpdateCompanion<OutboxRow> {
  final Value<int> seq;
  final Value<String> uuid;
  final Value<int> userId;
  final Value<String> kind;
  final Value<String> title;
  final Value<String> body;
  final Value<String> lines;
  final Value<DateTime> createdAt;
  final Value<String> status;
  final Value<String?> reason;
  final Value<DateTime?> sentAt;
  final Value<bool> settled;
  const OutboxRowsCompanion({
    this.seq = const Value.absent(),
    this.uuid = const Value.absent(),
    this.userId = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.lines = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.status = const Value.absent(),
    this.reason = const Value.absent(),
    this.sentAt = const Value.absent(),
    this.settled = const Value.absent(),
  });
  OutboxRowsCompanion.insert({
    this.seq = const Value.absent(),
    required String uuid,
    required int userId,
    required String kind,
    required String title,
    required String body,
    required String lines,
    required DateTime createdAt,
    required String status,
    this.reason = const Value.absent(),
    this.sentAt = const Value.absent(),
    this.settled = const Value.absent(),
  }) : uuid = Value(uuid),
       userId = Value(userId),
       kind = Value(kind),
       title = Value(title),
       body = Value(body),
       lines = Value(lines),
       createdAt = Value(createdAt),
       status = Value(status);
  static Insertable<OutboxRow> custom({
    Expression<int>? seq,
    Expression<String>? uuid,
    Expression<int>? userId,
    Expression<String>? kind,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? lines,
    Expression<DateTime>? createdAt,
    Expression<String>? status,
    Expression<String>? reason,
    Expression<DateTime>? sentAt,
    Expression<bool>? settled,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (uuid != null) 'uuid': uuid,
      if (userId != null) 'user_id': userId,
      if (kind != null) 'kind': kind,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (lines != null) 'lines': lines,
      if (createdAt != null) 'created_at': createdAt,
      if (status != null) 'status': status,
      if (reason != null) 'reason': reason,
      if (sentAt != null) 'sent_at': sentAt,
      if (settled != null) 'settled': settled,
    });
  }

  OutboxRowsCompanion copyWith({
    Value<int>? seq,
    Value<String>? uuid,
    Value<int>? userId,
    Value<String>? kind,
    Value<String>? title,
    Value<String>? body,
    Value<String>? lines,
    Value<DateTime>? createdAt,
    Value<String>? status,
    Value<String?>? reason,
    Value<DateTime?>? sentAt,
    Value<bool>? settled,
  }) {
    return OutboxRowsCompanion(
      seq: seq ?? this.seq,
      uuid: uuid ?? this.uuid,
      userId: userId ?? this.userId,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      body: body ?? this.body,
      lines: lines ?? this.lines,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      reason: reason ?? this.reason,
      sentAt: sentAt ?? this.sentAt,
      settled: settled ?? this.settled,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (lines.present) {
      map['lines'] = Variable<String>(lines.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (sentAt.present) {
      map['sent_at'] = Variable<DateTime>(sentAt.value);
    }
    if (settled.present) {
      map['settled'] = Variable<bool>(settled.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRowsCompanion(')
          ..write('seq: $seq, ')
          ..write('uuid: $uuid, ')
          ..write('userId: $userId, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('lines: $lines, ')
          ..write('createdAt: $createdAt, ')
          ..write('status: $status, ')
          ..write('reason: $reason, ')
          ..write('sentAt: $sentAt, ')
          ..write('settled: $settled')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LocationRowsTable locationRows = $LocationRowsTable(this);
  late final $CategoryRowsTable categoryRows = $CategoryRowsTable(this);
  late final $ProductRowsTable productRows = $ProductRowsTable(this);
  late final $PresentationRowsTable presentationRows = $PresentationRowsTable(this);
  late final $StockRowsTable stockRows = $StockRowsTable(this);
  late final $SupplierRowsTable supplierRows = $SupplierRowsTable(this);
  late final $CatalogSyncRowsTable catalogSyncRows = $CatalogSyncRowsTable(this);
  late final $ReceptionDraftRowsTable receptionDraftRows = $ReceptionDraftRowsTable(this);
  late final $OutboxRowsTable outboxRows = $OutboxRowsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    locationRows,
    categoryRows,
    productRows,
    presentationRows,
    stockRows,
    supplierRows,
    catalogSyncRows,
    receptionDraftRows,
    outboxRows,
  ];
}

typedef $$LocationRowsTableCreateCompanionBuilder = LocationRowsCompanion Function({
  Value<int> id,
  required String name,
  required String kind,
  required int position,
});
typedef $$LocationRowsTableUpdateCompanionBuilder = LocationRowsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> kind,
  Value<int> position,
});

class $$LocationRowsTableFilterComposer extends Composer<_$AppDatabase, $LocationRowsTable> {
  $$LocationRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => ColumnFilters(column));
}

class $$LocationRowsTableOrderingComposer extends Composer<_$AppDatabase, $LocationRowsTable> {
  $$LocationRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => ColumnOrderings(column));
}

class $$LocationRowsTableAnnotationComposer extends Composer<_$AppDatabase, $LocationRowsTable> {
  $$LocationRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$LocationRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocationRowsTable,
          LocationRow,
          $$LocationRowsTableFilterComposer,
          $$LocationRowsTableOrderingComposer,
          $$LocationRowsTableAnnotationComposer,
          $$LocationRowsTableCreateCompanionBuilder,
          $$LocationRowsTableUpdateCompanionBuilder,
          (LocationRow, BaseReferences<_$AppDatabase, $LocationRowsTable, LocationRow>),
          LocationRow,
          PrefetchHooks Function()
        > {
  $$LocationRowsTableTableManager(_$AppDatabase db, $LocationRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$LocationRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$LocationRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocationRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<int> position = const Value.absent(),
          }) => LocationRowsCompanion(id: id, name: name, kind: kind, position: position),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            required String kind,
            required int position,
          }) => LocationRowsCompanion.insert(id: id, name: name, kind: kind, position: position),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocationRowsTable, LocationRow>(table),
                  BaseReferences<_$AppDatabase, $LocationRowsTable, LocationRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocationRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocationRowsTable,
      LocationRow,
      $$LocationRowsTableFilterComposer,
      $$LocationRowsTableOrderingComposer,
      $$LocationRowsTableAnnotationComposer,
      $$LocationRowsTableCreateCompanionBuilder,
      $$LocationRowsTableUpdateCompanionBuilder,
      (LocationRow, BaseReferences<_$AppDatabase, $LocationRowsTable, LocationRow>),
      LocationRow,
      PrefetchHooks Function()
    >;
typedef $$CategoryRowsTableCreateCompanionBuilder = CategoryRowsCompanion Function({
  Value<int> id,
  required String name,
  Value<int?> parentId,
  Value<String?> icon,
});
typedef $$CategoryRowsTableUpdateCompanionBuilder = CategoryRowsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int?> parentId,
  Value<String?> icon,
});

class $$CategoryRowsTableFilterComposer extends Composer<_$AppDatabase, $CategoryRowsTable> {
  $$CategoryRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => ColumnFilters(column));
}

class $$CategoryRowsTableOrderingComposer extends Composer<_$AppDatabase, $CategoryRowsTable> {
  $$CategoryRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => ColumnOrderings(column));
}

class $$CategoryRowsTableAnnotationComposer extends Composer<_$AppDatabase, $CategoryRowsTable> {
  $$CategoryRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);
}

class $$CategoryRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoryRowsTable,
          CategoryRow,
          $$CategoryRowsTableFilterComposer,
          $$CategoryRowsTableOrderingComposer,
          $$CategoryRowsTableAnnotationComposer,
          $$CategoryRowsTableCreateCompanionBuilder,
          $$CategoryRowsTableUpdateCompanionBuilder,
          (CategoryRow, BaseReferences<_$AppDatabase, $CategoryRowsTable, CategoryRow>),
          CategoryRow,
          PrefetchHooks Function()
        > {
  $$CategoryRowsTableTableManager(_$AppDatabase db, $CategoryRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CategoryRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CategoryRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoryRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int?> parentId = const Value.absent(),
            Value<String?> icon = const Value.absent(),
          }) => CategoryRowsCompanion(id: id, name: name, parentId: parentId, icon: icon),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<int?> parentId = const Value.absent(),
            Value<String?> icon = const Value.absent(),
          }) => CategoryRowsCompanion.insert(id: id, name: name, parentId: parentId, icon: icon),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoryRowsTable, CategoryRow>(table),
                  BaseReferences<_$AppDatabase, $CategoryRowsTable, CategoryRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoryRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoryRowsTable,
      CategoryRow,
      $$CategoryRowsTableFilterComposer,
      $$CategoryRowsTableOrderingComposer,
      $$CategoryRowsTableAnnotationComposer,
      $$CategoryRowsTableCreateCompanionBuilder,
      $$CategoryRowsTableUpdateCompanionBuilder,
      (CategoryRow, BaseReferences<_$AppDatabase, $CategoryRowsTable, CategoryRow>),
      CategoryRow,
      PrefetchHooks Function()
    >;
typedef $$ProductRowsTableCreateCompanionBuilder = ProductRowsCompanion Function({
  Value<int> id,
  required String name,
  Value<String?> barcode,
  Value<String?> imageUrl,
  required int categoryId,
  required String categoryName,
  Value<String?> categoryIcon,
  required bool tracksExpiry,
  required bool trackStock,
  required int minStock,
  required int criticalStock,
});
typedef $$ProductRowsTableUpdateCompanionBuilder = ProductRowsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String?> barcode,
  Value<String?> imageUrl,
  Value<int> categoryId,
  Value<String> categoryName,
  Value<String?> categoryIcon,
  Value<bool> tracksExpiry,
  Value<bool> trackStock,
  Value<int> minStock,
  Value<int> criticalStock,
});

class $$ProductRowsTableFilterComposer extends Composer<_$AppDatabase, $ProductRowsTable> {
  $$ProductRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get categoryId =>
      $composableBuilder(column: $table.categoryId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categoryName =>
      $composableBuilder(column: $table.categoryName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categoryIcon =>
      $composableBuilder(column: $table.categoryIcon, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get tracksExpiry =>
      $composableBuilder(column: $table.tracksExpiry, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get trackStock =>
      $composableBuilder(column: $table.trackStock, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get minStock =>
      $composableBuilder(column: $table.minStock, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get criticalStock =>
      $composableBuilder(column: $table.criticalStock, builder: (column) => ColumnFilters(column));
}

class $$ProductRowsTableOrderingComposer extends Composer<_$AppDatabase, $ProductRowsTable> {
  $$ProductRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get categoryId =>
      $composableBuilder(column: $table.categoryId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoryName =>
      $composableBuilder(column: $table.categoryName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoryIcon =>
      $composableBuilder(column: $table.categoryIcon, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get tracksExpiry =>
      $composableBuilder(column: $table.tracksExpiry, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get trackStock =>
      $composableBuilder(column: $table.trackStock, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get minStock =>
      $composableBuilder(column: $table.minStock, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get criticalStock => $composableBuilder(
    column: $table.criticalStock,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductRowsTableAnnotationComposer extends Composer<_$AppDatabase, $ProductRowsTable> {
  $$ProductRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<int> get categoryId =>
      $composableBuilder(column: $table.categoryId, builder: (column) => column);

  GeneratedColumn<String> get categoryName =>
      $composableBuilder(column: $table.categoryName, builder: (column) => column);

  GeneratedColumn<String> get categoryIcon =>
      $composableBuilder(column: $table.categoryIcon, builder: (column) => column);

  GeneratedColumn<bool> get tracksExpiry =>
      $composableBuilder(column: $table.tracksExpiry, builder: (column) => column);

  GeneratedColumn<bool> get trackStock =>
      $composableBuilder(column: $table.trackStock, builder: (column) => column);

  GeneratedColumn<int> get minStock =>
      $composableBuilder(column: $table.minStock, builder: (column) => column);

  GeneratedColumn<int> get criticalStock =>
      $composableBuilder(column: $table.criticalStock, builder: (column) => column);
}

class $$ProductRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductRowsTable,
          ProductRow,
          $$ProductRowsTableFilterComposer,
          $$ProductRowsTableOrderingComposer,
          $$ProductRowsTableAnnotationComposer,
          $$ProductRowsTableCreateCompanionBuilder,
          $$ProductRowsTableUpdateCompanionBuilder,
          (ProductRow, BaseReferences<_$AppDatabase, $ProductRowsTable, ProductRow>),
          ProductRow,
          PrefetchHooks Function()
        > {
  $$ProductRowsTableTableManager(_$AppDatabase db, $ProductRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ProductRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ProductRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<String> categoryName = const Value.absent(),
                Value<String?> categoryIcon = const Value.absent(),
                Value<bool> tracksExpiry = const Value.absent(),
                Value<bool> trackStock = const Value.absent(),
                Value<int> minStock = const Value.absent(),
                Value<int> criticalStock = const Value.absent(),
              }) => ProductRowsCompanion(
                id: id,
                name: name,
                barcode: barcode,
                imageUrl: imageUrl,
                categoryId: categoryId,
                categoryName: categoryName,
                categoryIcon: categoryIcon,
                tracksExpiry: tracksExpiry,
                trackStock: trackStock,
                minStock: minStock,
                criticalStock: criticalStock,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> barcode = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                required int categoryId,
                required String categoryName,
                Value<String?> categoryIcon = const Value.absent(),
                required bool tracksExpiry,
                required bool trackStock,
                required int minStock,
                required int criticalStock,
              }) => ProductRowsCompanion.insert(
                id: id,
                name: name,
                barcode: barcode,
                imageUrl: imageUrl,
                categoryId: categoryId,
                categoryName: categoryName,
                categoryIcon: categoryIcon,
                tracksExpiry: tracksExpiry,
                trackStock: trackStock,
                minStock: minStock,
                criticalStock: criticalStock,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductRowsTable, ProductRow>(table),
                  BaseReferences<_$AppDatabase, $ProductRowsTable, ProductRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProductRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductRowsTable,
      ProductRow,
      $$ProductRowsTableFilterComposer,
      $$ProductRowsTableOrderingComposer,
      $$ProductRowsTableAnnotationComposer,
      $$ProductRowsTableCreateCompanionBuilder,
      $$ProductRowsTableUpdateCompanionBuilder,
      (ProductRow, BaseReferences<_$AppDatabase, $ProductRowsTable, ProductRow>),
      ProductRow,
      PrefetchHooks Function()
    >;
typedef $$PresentationRowsTableCreateCompanionBuilder = PresentationRowsCompanion Function({
  Value<int> id,
  required int productId,
  required String name,
  required int unitsTotal,
  Value<String?> barcode,
});
typedef $$PresentationRowsTableUpdateCompanionBuilder = PresentationRowsCompanion Function({
  Value<int> id,
  Value<int> productId,
  Value<String> name,
  Value<int> unitsTotal,
  Value<String?> barcode,
});

class $$PresentationRowsTableFilterComposer
    extends Composer<_$AppDatabase, $PresentationRowsTable> {
  $$PresentationRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get unitsTotal =>
      $composableBuilder(column: $table.unitsTotal, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => ColumnFilters(column));
}

class $$PresentationRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $PresentationRowsTable> {
  $$PresentationRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get unitsTotal =>
      $composableBuilder(column: $table.unitsTotal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => ColumnOrderings(column));
}

class $$PresentationRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PresentationRowsTable> {
  $$PresentationRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get unitsTotal =>
      $composableBuilder(column: $table.unitsTotal, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);
}

class $$PresentationRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PresentationRowsTable,
          PresentationRow,
          $$PresentationRowsTableFilterComposer,
          $$PresentationRowsTableOrderingComposer,
          $$PresentationRowsTableAnnotationComposer,
          $$PresentationRowsTableCreateCompanionBuilder,
          $$PresentationRowsTableUpdateCompanionBuilder,
          (PresentationRow, BaseReferences<_$AppDatabase, $PresentationRowsTable, PresentationRow>),
          PresentationRow,
          PrefetchHooks Function()
        > {
  $$PresentationRowsTableTableManager(_$AppDatabase db, $PresentationRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PresentationRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PresentationRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PresentationRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> productId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> unitsTotal = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
              }) => PresentationRowsCompanion(
                id: id,
                productId: productId,
                name: name,
                unitsTotal: unitsTotal,
                barcode: barcode,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int productId,
                required String name,
                required int unitsTotal,
                Value<String?> barcode = const Value.absent(),
              }) => PresentationRowsCompanion.insert(
                id: id,
                productId: productId,
                name: name,
                unitsTotal: unitsTotal,
                barcode: barcode,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PresentationRowsTable, PresentationRow>(table),
                  BaseReferences<_$AppDatabase, $PresentationRowsTable, PresentationRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PresentationRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PresentationRowsTable,
      PresentationRow,
      $$PresentationRowsTableFilterComposer,
      $$PresentationRowsTableOrderingComposer,
      $$PresentationRowsTableAnnotationComposer,
      $$PresentationRowsTableCreateCompanionBuilder,
      $$PresentationRowsTableUpdateCompanionBuilder,
      (PresentationRow, BaseReferences<_$AppDatabase, $PresentationRowsTable, PresentationRow>),
      PresentationRow,
      PrefetchHooks Function()
    >;
typedef $$StockRowsTableCreateCompanionBuilder = StockRowsCompanion Function({
  required int productId,
  required int locationId,
  required int units,
  Value<int> rowid,
});
typedef $$StockRowsTableUpdateCompanionBuilder = StockRowsCompanion Function({
  Value<int> productId,
  Value<int> locationId,
  Value<int> units,
  Value<int> rowid,
});

class $$StockRowsTableFilterComposer extends Composer<_$AppDatabase, $StockRowsTable> {
  $$StockRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get locationId =>
      $composableBuilder(column: $table.locationId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get units =>
      $composableBuilder(column: $table.units, builder: (column) => ColumnFilters(column));
}

class $$StockRowsTableOrderingComposer extends Composer<_$AppDatabase, $StockRowsTable> {
  $$StockRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get locationId =>
      $composableBuilder(column: $table.locationId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get units =>
      $composableBuilder(column: $table.units, builder: (column) => ColumnOrderings(column));
}

class $$StockRowsTableAnnotationComposer extends Composer<_$AppDatabase, $StockRowsTable> {
  $$StockRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<int> get locationId =>
      $composableBuilder(column: $table.locationId, builder: (column) => column);

  GeneratedColumn<int> get units =>
      $composableBuilder(column: $table.units, builder: (column) => column);
}

class $$StockRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StockRowsTable,
          StockRow,
          $$StockRowsTableFilterComposer,
          $$StockRowsTableOrderingComposer,
          $$StockRowsTableAnnotationComposer,
          $$StockRowsTableCreateCompanionBuilder,
          $$StockRowsTableUpdateCompanionBuilder,
          (StockRow, BaseReferences<_$AppDatabase, $StockRowsTable, StockRow>),
          StockRow,
          PrefetchHooks Function()
        > {
  $$StockRowsTableTableManager(_$AppDatabase db, $StockRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$StockRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$StockRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> productId = const Value.absent(),
                Value<int> locationId = const Value.absent(),
                Value<int> units = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockRowsCompanion(
                productId: productId,
                locationId: locationId,
                units: units,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int productId,
                required int locationId,
                required int units,
                Value<int> rowid = const Value.absent(),
              }) => StockRowsCompanion.insert(
                productId: productId,
                locationId: locationId,
                units: units,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StockRowsTable, StockRow>(table),
                  BaseReferences<_$AppDatabase, $StockRowsTable, StockRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StockRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StockRowsTable,
      StockRow,
      $$StockRowsTableFilterComposer,
      $$StockRowsTableOrderingComposer,
      $$StockRowsTableAnnotationComposer,
      $$StockRowsTableCreateCompanionBuilder,
      $$StockRowsTableUpdateCompanionBuilder,
      (StockRow, BaseReferences<_$AppDatabase, $StockRowsTable, StockRow>),
      StockRow,
      PrefetchHooks Function()
    >;
typedef $$SupplierRowsTableCreateCompanionBuilder = SupplierRowsCompanion Function({
  Value<int> id,
  required String name,
  required String deliveryDays,
});
typedef $$SupplierRowsTableUpdateCompanionBuilder = SupplierRowsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> deliveryDays,
});

class $$SupplierRowsTableFilterComposer extends Composer<_$AppDatabase, $SupplierRowsTable> {
  $$SupplierRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deliveryDays =>
      $composableBuilder(column: $table.deliveryDays, builder: (column) => ColumnFilters(column));
}

class $$SupplierRowsTableOrderingComposer extends Composer<_$AppDatabase, $SupplierRowsTable> {
  $$SupplierRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deliveryDays =>
      $composableBuilder(column: $table.deliveryDays, builder: (column) => ColumnOrderings(column));
}

class $$SupplierRowsTableAnnotationComposer extends Composer<_$AppDatabase, $SupplierRowsTable> {
  $$SupplierRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get deliveryDays =>
      $composableBuilder(column: $table.deliveryDays, builder: (column) => column);
}

class $$SupplierRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SupplierRowsTable,
          SupplierRow,
          $$SupplierRowsTableFilterComposer,
          $$SupplierRowsTableOrderingComposer,
          $$SupplierRowsTableAnnotationComposer,
          $$SupplierRowsTableCreateCompanionBuilder,
          $$SupplierRowsTableUpdateCompanionBuilder,
          (SupplierRow, BaseReferences<_$AppDatabase, $SupplierRowsTable, SupplierRow>),
          SupplierRow,
          PrefetchHooks Function()
        > {
  $$SupplierRowsTableTableManager(_$AppDatabase db, $SupplierRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SupplierRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SupplierRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SupplierRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> deliveryDays = const Value.absent(),
          }) => SupplierRowsCompanion(id: id, name: name, deliveryDays: deliveryDays),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            required String deliveryDays,
          }) => SupplierRowsCompanion.insert(id: id, name: name, deliveryDays: deliveryDays),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SupplierRowsTable, SupplierRow>(table),
                  BaseReferences<_$AppDatabase, $SupplierRowsTable, SupplierRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SupplierRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SupplierRowsTable,
      SupplierRow,
      $$SupplierRowsTableFilterComposer,
      $$SupplierRowsTableOrderingComposer,
      $$SupplierRowsTableAnnotationComposer,
      $$SupplierRowsTableCreateCompanionBuilder,
      $$SupplierRowsTableUpdateCompanionBuilder,
      (SupplierRow, BaseReferences<_$AppDatabase, $SupplierRowsTable, SupplierRow>),
      SupplierRow,
      PrefetchHooks Function()
    >;
typedef $$CatalogSyncRowsTableCreateCompanionBuilder = CatalogSyncRowsCompanion Function({
  Value<int> id,
  required DateTime syncedAt,
  required String version,
});
typedef $$CatalogSyncRowsTableUpdateCompanionBuilder = CatalogSyncRowsCompanion Function({
  Value<int> id,
  Value<DateTime> syncedAt,
  Value<String> version,
});

class $$CatalogSyncRowsTableFilterComposer extends Composer<_$AppDatabase, $CatalogSyncRowsTable> {
  $$CatalogSyncRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnFilters(column));
}

class $$CatalogSyncRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $CatalogSyncRowsTable> {
  $$CatalogSyncRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnOrderings(column));
}

class $$CatalogSyncRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CatalogSyncRowsTable> {
  $$CatalogSyncRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);
}

class $$CatalogSyncRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CatalogSyncRowsTable,
          CatalogSyncRow,
          $$CatalogSyncRowsTableFilterComposer,
          $$CatalogSyncRowsTableOrderingComposer,
          $$CatalogSyncRowsTableAnnotationComposer,
          $$CatalogSyncRowsTableCreateCompanionBuilder,
          $$CatalogSyncRowsTableUpdateCompanionBuilder,
          (CatalogSyncRow, BaseReferences<_$AppDatabase, $CatalogSyncRowsTable, CatalogSyncRow>),
          CatalogSyncRow,
          PrefetchHooks Function()
        > {
  $$CatalogSyncRowsTableTableManager(_$AppDatabase db, $CatalogSyncRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CatalogSyncRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CatalogSyncRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CatalogSyncRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<DateTime> syncedAt = const Value.absent(),
            Value<String> version = const Value.absent(),
          }) => CatalogSyncRowsCompanion(id: id, syncedAt: syncedAt, version: version),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required DateTime syncedAt,
            required String version,
          }) => CatalogSyncRowsCompanion.insert(id: id, syncedAt: syncedAt, version: version),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CatalogSyncRowsTable, CatalogSyncRow>(table),
                  BaseReferences<_$AppDatabase, $CatalogSyncRowsTable, CatalogSyncRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CatalogSyncRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CatalogSyncRowsTable,
      CatalogSyncRow,
      $$CatalogSyncRowsTableFilterComposer,
      $$CatalogSyncRowsTableOrderingComposer,
      $$CatalogSyncRowsTableAnnotationComposer,
      $$CatalogSyncRowsTableCreateCompanionBuilder,
      $$CatalogSyncRowsTableUpdateCompanionBuilder,
      (CatalogSyncRow, BaseReferences<_$AppDatabase, $CatalogSyncRowsTable, CatalogSyncRow>),
      CatalogSyncRow,
      PrefetchHooks Function()
    >;
typedef $$ReceptionDraftRowsTableCreateCompanionBuilder = ReceptionDraftRowsCompanion Function({
  required String id,
  required int userId,
  required int supplierId,
  Value<String> note,
  required String lines,
  required DateTime startedAt,
  Value<int> rowid,
});
typedef $$ReceptionDraftRowsTableUpdateCompanionBuilder = ReceptionDraftRowsCompanion Function({
  Value<String> id,
  Value<int> userId,
  Value<int> supplierId,
  Value<String> note,
  Value<String> lines,
  Value<DateTime> startedAt,
  Value<int> rowid,
});

class $$ReceptionDraftRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ReceptionDraftRowsTable> {
  $$ReceptionDraftRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get supplierId =>
      $composableBuilder(column: $table.supplierId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lines =>
      $composableBuilder(column: $table.lines, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => ColumnFilters(column));
}

class $$ReceptionDraftRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReceptionDraftRowsTable> {
  $$ReceptionDraftRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get supplierId =>
      $composableBuilder(column: $table.supplierId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lines =>
      $composableBuilder(column: $table.lines, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => ColumnOrderings(column));
}

class $$ReceptionDraftRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReceptionDraftRowsTable> {
  $$ReceptionDraftRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<int> get supplierId =>
      $composableBuilder(column: $table.supplierId, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get lines =>
      $composableBuilder(column: $table.lines, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);
}

class $$ReceptionDraftRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReceptionDraftRowsTable,
          ReceptionDraftRow,
          $$ReceptionDraftRowsTableFilterComposer,
          $$ReceptionDraftRowsTableOrderingComposer,
          $$ReceptionDraftRowsTableAnnotationComposer,
          $$ReceptionDraftRowsTableCreateCompanionBuilder,
          $$ReceptionDraftRowsTableUpdateCompanionBuilder,
          (
            ReceptionDraftRow,
            BaseReferences<_$AppDatabase, $ReceptionDraftRowsTable, ReceptionDraftRow>,
          ),
          ReceptionDraftRow,
          PrefetchHooks Function()
        > {
  $$ReceptionDraftRowsTableTableManager(_$AppDatabase db, $ReceptionDraftRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReceptionDraftRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReceptionDraftRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReceptionDraftRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> userId = const Value.absent(),
                Value<int> supplierId = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> lines = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReceptionDraftRowsCompanion(
                id: id,
                userId: userId,
                supplierId: supplierId,
                note: note,
                lines: lines,
                startedAt: startedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int userId,
                required int supplierId,
                Value<String> note = const Value.absent(),
                required String lines,
                required DateTime startedAt,
                Value<int> rowid = const Value.absent(),
              }) => ReceptionDraftRowsCompanion.insert(
                id: id,
                userId: userId,
                supplierId: supplierId,
                note: note,
                lines: lines,
                startedAt: startedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReceptionDraftRowsTable, ReceptionDraftRow>(table),
                  BaseReferences<_$AppDatabase, $ReceptionDraftRowsTable, ReceptionDraftRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReceptionDraftRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReceptionDraftRowsTable,
      ReceptionDraftRow,
      $$ReceptionDraftRowsTableFilterComposer,
      $$ReceptionDraftRowsTableOrderingComposer,
      $$ReceptionDraftRowsTableAnnotationComposer,
      $$ReceptionDraftRowsTableCreateCompanionBuilder,
      $$ReceptionDraftRowsTableUpdateCompanionBuilder,
      (
        ReceptionDraftRow,
        BaseReferences<_$AppDatabase, $ReceptionDraftRowsTable, ReceptionDraftRow>,
      ),
      ReceptionDraftRow,
      PrefetchHooks Function()
    >;
typedef $$OutboxRowsTableCreateCompanionBuilder = OutboxRowsCompanion Function({
  Value<int> seq,
  required String uuid,
  required int userId,
  required String kind,
  required String title,
  required String body,
  required String lines,
  required DateTime createdAt,
  required String status,
  Value<String?> reason,
  Value<DateTime?> sentAt,
  Value<bool> settled,
});
typedef $$OutboxRowsTableUpdateCompanionBuilder = OutboxRowsCompanion Function({
  Value<int> seq,
  Value<String> uuid,
  Value<int> userId,
  Value<String> kind,
  Value<String> title,
  Value<String> body,
  Value<String> lines,
  Value<DateTime> createdAt,
  Value<String> status,
  Value<String?> reason,
  Value<DateTime?> sentAt,
  Value<bool> settled,
});

class $$OutboxRowsTableFilterComposer extends Composer<_$AppDatabase, $OutboxRowsTable> {
  $$OutboxRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lines =>
      $composableBuilder(column: $table.lines, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get sentAt =>
      $composableBuilder(column: $table.sentAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get settled =>
      $composableBuilder(column: $table.settled, builder: (column) => ColumnFilters(column));
}

class $$OutboxRowsTableOrderingComposer extends Composer<_$AppDatabase, $OutboxRowsTable> {
  $$OutboxRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lines =>
      $composableBuilder(column: $table.lines, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get sentAt =>
      $composableBuilder(column: $table.sentAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get settled =>
      $composableBuilder(column: $table.settled, builder: (column) => ColumnOrderings(column));
}

class $$OutboxRowsTableAnnotationComposer extends Composer<_$AppDatabase, $OutboxRowsTable> {
  $$OutboxRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<int> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get lines =>
      $composableBuilder(column: $table.lines, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<DateTime> get sentAt =>
      $composableBuilder(column: $table.sentAt, builder: (column) => column);

  GeneratedColumn<bool> get settled =>
      $composableBuilder(column: $table.settled, builder: (column) => column);
}

class $$OutboxRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxRowsTable,
          OutboxRow,
          $$OutboxRowsTableFilterComposer,
          $$OutboxRowsTableOrderingComposer,
          $$OutboxRowsTableAnnotationComposer,
          $$OutboxRowsTableCreateCompanionBuilder,
          $$OutboxRowsTableUpdateCompanionBuilder,
          (OutboxRow, BaseReferences<_$AppDatabase, $OutboxRowsTable, OutboxRow>),
          OutboxRow,
          PrefetchHooks Function()
        > {
  $$OutboxRowsTableTableManager(_$AppDatabase db, $OutboxRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$OutboxRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$OutboxRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<int> userId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> lines = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<DateTime?> sentAt = const Value.absent(),
                Value<bool> settled = const Value.absent(),
              }) => OutboxRowsCompanion(
                seq: seq,
                uuid: uuid,
                userId: userId,
                kind: kind,
                title: title,
                body: body,
                lines: lines,
                createdAt: createdAt,
                status: status,
                reason: reason,
                sentAt: sentAt,
                settled: settled,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String uuid,
                required int userId,
                required String kind,
                required String title,
                required String body,
                required String lines,
                required DateTime createdAt,
                required String status,
                Value<String?> reason = const Value.absent(),
                Value<DateTime?> sentAt = const Value.absent(),
                Value<bool> settled = const Value.absent(),
              }) => OutboxRowsCompanion.insert(
                seq: seq,
                uuid: uuid,
                userId: userId,
                kind: kind,
                title: title,
                body: body,
                lines: lines,
                createdAt: createdAt,
                status: status,
                reason: reason,
                sentAt: sentAt,
                settled: settled,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxRowsTable, OutboxRow>(table),
                  BaseReferences<_$AppDatabase, $OutboxRowsTable, OutboxRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxRowsTable,
      OutboxRow,
      $$OutboxRowsTableFilterComposer,
      $$OutboxRowsTableOrderingComposer,
      $$OutboxRowsTableAnnotationComposer,
      $$OutboxRowsTableCreateCompanionBuilder,
      $$OutboxRowsTableUpdateCompanionBuilder,
      (OutboxRow, BaseReferences<_$AppDatabase, $OutboxRowsTable, OutboxRow>),
      OutboxRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LocationRowsTableTableManager get locationRows =>
      $$LocationRowsTableTableManager(_db, _db.locationRows);
  $$CategoryRowsTableTableManager get categoryRows =>
      $$CategoryRowsTableTableManager(_db, _db.categoryRows);
  $$ProductRowsTableTableManager get productRows =>
      $$ProductRowsTableTableManager(_db, _db.productRows);
  $$PresentationRowsTableTableManager get presentationRows =>
      $$PresentationRowsTableTableManager(_db, _db.presentationRows);
  $$StockRowsTableTableManager get stockRows => $$StockRowsTableTableManager(_db, _db.stockRows);
  $$SupplierRowsTableTableManager get supplierRows =>
      $$SupplierRowsTableTableManager(_db, _db.supplierRows);
  $$CatalogSyncRowsTableTableManager get catalogSyncRows =>
      $$CatalogSyncRowsTableTableManager(_db, _db.catalogSyncRows);
  $$ReceptionDraftRowsTableTableManager get receptionDraftRows =>
      $$ReceptionDraftRowsTableTableManager(_db, _db.receptionDraftRows);
  $$OutboxRowsTableTableManager get outboxRows =>
      $$OutboxRowsTableTableManager(_db, _db.outboxRows);
}
