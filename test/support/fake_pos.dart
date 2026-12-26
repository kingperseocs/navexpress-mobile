import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:navexpress_mobile/app/app.dart';
import 'package:navexpress_mobile/core/database/app_database.dart';
import 'package:navexpress_mobile/core/network/api_client.dart';
import 'package:navexpress_mobile/features/auth/data/session_store.dart';
import 'package:navexpress_mobile/features/auth/domain/app_user.dart';
import 'package:navexpress_mobile/features/products/presentation/photo_taker.dart';
import 'package:navexpress_mobile/features/scanner/presentation/scan_feedback.dart';
import 'package:navexpress_mobile/features/scanner/presentation/scanner_camera.dart';

const ana = AppUser(id: 1, name: 'Ana', username: 'ana', role: UserRole.warehouse);

AppDatabase memoryDatabase() {
  // Each test has its own, never shared.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
}

Map<String, dynamic> productJson(
  int id,
  String name, {
  (int, String, String?) category = (1, 'Bebidas', 'bebidas'),
  String? barcode,
  bool trackStock = true,
  bool tracksExpiry = false,
  int warehouse = 0,
  int store = 0,
  int machine = 0,
}) => {
  'id': id,
  'name': name,
  'barcode': barcode,
  'imageUrl': null,
  'categoryId': category.$1,
  'categoryName': category.$2,
  'categoryIcon': category.$3,
  'tracksExpiry': tracksExpiry,
  'trackStock': trackStock,
  'minStock': 10,
  'criticalStock': 5,
  'stock': [
    {'locationId': 1, 'units': warehouse},
    {'locationId': 2, 'units': store},
    {'locationId': 3, 'units': machine},
  ],
};

Map<String, dynamic> stockJson(List<Map<String, dynamic>> products, {String version = 'v1'}) => {
  'version': version,
  'categories': [
    {'id': 6, 'name': 'Chocolates', 'parentId': 5, 'icon': 'chocolates'},
    {'id': 1, 'name': 'Bebidas', 'parentId': null, 'icon': 'bebidas'},
    {'id': 5, 'name': 'Snacks', 'parentId': null, 'icon': 'snacks'},
    {'id': 2, 'name': 'Aguas', 'parentId': 1, 'icon': 'aguas'},
  ],
  'locations': [
    {'id': 1, 'name': 'Almacén-Home', 'kind': 'warehouse'},
    {'id': 2, 'name': 'Corpac-Hco', 'kind': 'store'},
    {'id': 3, 'name': 'Máquina 1', 'kind': 'vending'},
  ],
  'suppliers': [
    {
      'id': 1,
      'name': 'Backus',
      'deliveryDays': [0, 1, 2, 3, 4, 5, 6],
    },
    {'id': 2, 'name': 'Costa', 'deliveryDays': <int>[]},
  ],
  'products': products,
  'presentations': [
    {'id': 9, 'productId': 1, 'name': 'Caja', 'unitsTotal': 24, 'barcode': '17750885004135'},
  ],
};

final sampleProducts = [
  productJson(1, 'Inca Kola 500 ml', barcode: '7750885004138', warehouse: 48, store: 8, machine: 3),
  productJson(2, 'Agua San Luis', category: (2, 'Aguas', 'aguas'), warehouse: 30, store: 24),
  productJson(3, 'Galleta Oreo', category: (3, 'Galletas', 'galletas'), warehouse: 4, store: 0),
  productJson(4, 'Café Altomayo', category: (4, 'Café', 'cafe'), trackStock: false),
];

/// Records the beeps instead of playing them.
class FakeFeedback implements ScanFeedback {
  final List<String> played = [];

  @override
  void succeeded() => played.add('ok');

  @override
  void failed() => played.add('error');
}

/// The app with a pretend POS behind it: real screens, session and HTTP
/// client; only the network and the phone's storage are replaced.
class FakePos implements HttpClientAdapter, SessionStore {
  Session? saved;
  bool online = true;

  /// Answers by path: (status, body).
  final Map<String, (int, Object)> answers = {
    '/auth/login': (200, {'token': 'tok-1', 'user': ana.toJson()}),
    '/auth/me': (200, {'user': ana.toJson()}),
    '/auth/logout': (200, {'ok': true}),
    '/stock': (200, stockJson(sampleProducts)),
  };
  final List<RequestOptions> requests = [];

  /// What the phone keeps: hand the same one to a second app to reopen it.
  AppDatabase database = memoryDatabase();
  final feedback = FakeFeedback();

  /// Puts a code in front of the pretend camera, while the scanner is open.
  late ValueChanged<String> scan;

  /// What the phone's camera app hands over.
  Uint8List? photo;

  List<RequestOptions> requestsTo(String path) => [
    for (final request in requests)
      if (request.uri.path == path) request,
  ];

  Widget app() {
    final dio = Dio(BaseOptions(baseUrl: 'http://pos.test'))..httpClientAdapter = this;
    return ProviderScope(
      key: UniqueKey(),
      overrides: [
        dioProvider.overrideWithValue(dio),
        sessionStoreProvider.overrideWithValue(this),
        databaseProvider.overrideWithValue(database),
        scanFeedbackProvider.overrideWithValue(feedback),
        photoTakerProvider.overrideWithValue(() async => photo),
        scannerCameraProvider.overrideWithValue((onCode) {
          scan = onCode;
          return const CustomPaint(painter: ScanFramePainter(), child: SizedBox.expand());
        }),
      ],
      child: const NaveXpressApp(),
    );
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (!online) {
      throw DioException.connectionError(requestOptions: options, reason: 'offline');
    }
    final (status, body) = answers[options.uri.path]!;
    if (body case {'version': final String version}
        when options.headers['X-Catalog-Version'] == version) {
      return ResponseBody.fromString('', 304);
    }
    final isText = body is String;
    return ResponseBody.fromString(
      isText ? body : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [isText ? 'text/html' : Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}

  @override
  Future<Session?> read() async => saved;

  @override
  Future<void> write(Session session) async => saved = session;

  @override
  Future<void> clear() async => saved = null;
}

/// The splash never stops animating, so pumpAndSettle can't be used.
Future<void> pumpFor(WidgetTester tester, Duration time) async {
  const frame = Duration(milliseconds: 16);
  for (var t = Duration.zero; t < time; t += frame) {
    await tester.pump(frame);
  }
}
