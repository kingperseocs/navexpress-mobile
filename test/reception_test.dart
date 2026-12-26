import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:navexpress_mobile/features/auth/domain/app_user.dart';
import 'package:navexpress_mobile/features/outbox/data/outbox_repository.dart';
import 'package:navexpress_mobile/features/outbox/domain/outbox_entry.dart';
import 'package:navexpress_mobile/features/receptions/domain/reception.dart';
import 'package:navexpress_mobile/features/stock/data/catalog_repository.dart';

import 'support/fake_pos.dart';

const _unit = '7750885004138';
const _box = '17750885004135';

void main() {
  late FakePos pos;
  setUp(() {
    pos = FakePos()..saved = const Session(token: 'tok-1', user: ana);
    pos.answers['/receptions'] = (200, {'id': 31});
  });

  Future<void> settle(WidgetTester tester) => pumpFor(tester, const Duration(milliseconds: 700));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2312); // Huawei P30 lite
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(pos.app());
    await pumpFor(tester, const Duration(seconds: 5));
  }

  Future<void> scan(WidgetTester tester, String code) async {
    pos.scan(code);
    await settle(tester);
  }

  /// Opens Backus and counts a box (24) and a unit.
  Future<void> countBackus(WidgetTester tester) async {
    await tap(tester, find.text('Entrada'));
    await tap(tester, find.text('Backus'));
    await scan(tester, _box);
    await scan(tester, _unit);
  }

  Future<void> save(WidgetTester tester) async {
    await tap(tester, find.text('Revisar'));
    await tap(tester, find.text('Guardar entrada'));
  }

  Future<int> warehouseUnits() async {
    final catalog = await CatalogRepository(pos.database).watch(userId: ana.id).first;
    return catalog!.product(1)!.units[1]!;
  }

  testWidgets('counts a delivery and the POS gets it as the web would send it', (tester) async {
    await open(tester);
    await countBackus(tester);
    expect(find.text('25 und'), findsOneWidget);
    expect(pos.feedback.played, ['ok', 'ok']);

    await tap(tester, find.byTooltip('Uno más').first);
    expect(find.text('26 und'), findsOneWidget);
    await tap(tester, find.text('Revisar'));
    expect(find.text('1 × Caja de 24'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('reception-note')), 'Caja golpeada');
    await settle(tester);
    await tap(tester, find.text('Guardar entrada'));

    final body = pos.requestsTo('/receptions').single.data as Map<String, dynamic>;
    expect(DateTime.parse(body['countedAt'] as String).isUtc, isTrue);
    expect(body['reception'], {
      'supplierId': 1,
      'note': 'Caja golpeada',
      'lines': [
        {
          'productId': 1,
          'presentationId': null,
          'quantity': 2,
          'expiresAt': null,
          'captureSource': 'manual',
        },
        {
          'productId': 1,
          'presentationId': 9,
          'quantity': 1,
          'expiresAt': null,
          'captureSource': 'scan',
        },
      ],
    });
    expect(find.text('Enviado'), findsOneWidget);
    expect(find.text('Todo llegó al POS.'), findsOneWidget);
  });

  testWidgets('without connection it waits, and goes alone and only once later', (tester) async {
    await open(tester);
    pos.online = false;
    await countBackus(tester);
    await save(tester);
    expect(find.text('Pendiente'), findsOneWidget);
    expect(find.textContaining('Sin conexión con el POS'), findsOneWidget);
    // 48 in the POS + 25 recorded here.
    expect(await tester.runAsync(warehouseUnits), 73);
    final first = pos.requestsTo('/receptions').single.data as Map<String, dynamic>;

    // Closed and opened again: it is still there.
    await open(tester);
    await tap(tester, find.text('Pendientes'));
    expect(find.text('Pendiente'), findsOneWidget);

    pos
      ..online = true
      ..answers['/stock'] = (
        200,
        stockJson([
          productJson(1, 'Inca Kola 500 ml', barcode: _unit, warehouse: 73),
        ], version: 'v2'),
      );
    await pumpFor(tester, const Duration(seconds: 16));
    expect(find.text('Enviado'), findsOneWidget);
    final last = pos.requestsTo('/receptions').last.data as Map<String, dynamic>;
    expect(last, first, reason: 'same uuid: the POS recognises it');
    // Counted by the POS now, not twice.
    expect(await tester.runAsync(warehouseUnits), 73);

    final sends = pos.requestsTo('/receptions').length;
    await pumpFor(tester, const Duration(seconds: 16));
    expect(pos.requestsTo('/receptions'), hasLength(sends));
  });

  testWidgets('the count survives closing the app', (tester) async {
    await open(tester);
    await countBackus(tester);
    await open(tester);
    await tap(tester, find.text('Entrada'));
    expect(find.text('En curso'), findsOneWidget);
    await tap(tester, find.textContaining('1 producto · 25 und'));
    expect(find.text('Inca Kola 500 ml'), findsNWidgets(2));
  });

  testWidgets('a refused one says why, stays, and can be corrected', (tester) async {
    pos.answers['/receptions'] = (
      422,
      {'code': 'invalid_request', 'error': 'Línea 1: presentación no válida'},
    );
    await open(tester);
    await countBackus(tester);
    await save(tester);
    expect(find.text('Línea 1: presentación no válida'), findsOneWidget);
    expect(await tester.runAsync(warehouseUnits), 48, reason: 'it did not enter');

    await tap(tester, find.text('Corregir'));
    expect(find.text('Entrada a Almacén-Home'), findsOneWidget);
    pos.answers['/receptions'] = (200, {'id': 31});
    await tap(tester, find.byTooltip('Quitar').last);
    await save(tester);
    expect(find.text('Enviado'), findsOneWidget);
    expect(find.text('Por revisar'), findsNothing);
  });

  testWidgets('a failure of the POS is not taken for a refusal', (tester) async {
    pos.answers['/receptions'] = (500, 'boom');
    await open(tester);
    await countBackus(tester);
    await save(tester);
    expect(find.text('Pendiente'), findsOneWidget);
  });

  testWidgets('asks for the expiry date before saving', (tester) async {
    pos.answers['/stock'] = (
      200,
      stockJson([productJson(1, 'Leche Gloria', barcode: _unit, tracksExpiry: true)]),
    );
    await open(tester);
    await tap(tester, find.text('Entrada'));
    await tap(tester, find.text('Backus'));
    await scan(tester, _unit);
    await tap(tester, find.text('Revisar'));
    expect(find.text('Falta el vencimiento de Leche Gloria.'), findsOneWidget);

    await tap(tester, find.text('Vencimiento'));
    expect(find.text('Fecha de vencimiento'), findsOneWidget);
    await tap(tester, find.widgetWithText(TextButton, 'Aceptar'));
    expect(find.textContaining('Vence '), findsOneWidget);
    await save(tester);
    final body = pos.requestsTo('/receptions').single.data as Map<String, dynamic>;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    expect(((body['reception'] as Map)['lines'] as List).single['expiresAt'], today);
  });

  testWidgets('one product with two expiry dates goes as two lots', (tester) async {
    pos.answers['/stock'] = (
      200,
      stockJson([productJson(1, 'Leche Gloria', barcode: _unit, tracksExpiry: true)]),
    );
    final now = DateTime.now();
    String next(int day) =>
        DateTime(now.year, now.month + 1, day).toIso8601String().substring(0, 10);
    Future<void> pickDay(int day) async {
      await tap(
        tester,
        find.byWidgetPredicate(
          (w) =>
              w is IconButton &&
              (w.tooltip ?? '').toLowerCase().contains(RegExp('siguiente|próximo')),
        ),
      );
      await tap(tester, find.text('$day'));
      await tap(tester, find.widgetWithText(TextButton, 'Aceptar'));
    }

    await open(tester);
    await tap(tester, find.text('Entrada'));
    await tap(tester, find.text('Backus'));
    await scan(tester, _unit);
    await tap(tester, find.text('Vencimiento'));
    await pickDay(10);
    await tap(tester, find.text('También llegó con otra fecha'));
    await pickDay(20);
    // Reads go to the date counted last.
    await pumpFor(tester, const Duration(seconds: 2));
    await scan(tester, _unit);
    expect(find.text('3 und'), findsWidgets);
    expect(find.text('1 producto'), findsOneWidget);

    await save(tester);
    final body = pos.requestsTo('/receptions').single.data as Map<String, dynamic>;
    final lines = ((body['reception'] as Map)['lines'] as List).cast<Map<String, dynamic>>();
    expect(
      [for (final l in lines) (l['quantity'], l['expiresAt'])],
      [(2, next(20)), (1, next(10))],
    );
    expect(lines.first.containsKey('lot'), isFalse, reason: 'the POS refuses unknown fields');
  });

  test('lots with the same date become one, and survive being corrected', () {
    const line = ReceptionLine(productId: 1, presentationId: null, quantity: 4, scanned: true);
    var draft = ReceptionDraft(
      id: 'a',
      supplierId: 1,
      startedAt: DateTime(2026),
      lines: [line],
    ).setExpiry(line.key, '2027-01-10');
    draft = draft.addLot(line);
    draft = draft.setExpiry(draft.lines.first.key, '2027-02-20');
    final again = ReceptionLine.listFromJson([for (final l in draft.lines) l.toPosJson()]);
    expect(again.map((l) => l.key).toSet(), hasLength(2));

    final merged = draft.setExpiry(draft.lines.first.key, '2027-01-10');
    expect(merged.lines.single.quantity, 5);
  });

  testWidgets('types a large count, removes with undo, and picks by hand', (tester) async {
    await open(tester);
    await tap(tester, find.text('Entrada'));
    await tap(tester, find.text('Backus'));
    await tap(tester, find.text('Buscar a mano'));
    await tester.enterText(find.byKey(const Key('picker-search')), 'inca');
    await settle(tester);
    await tap(tester, find.text('Inca Kola 500 ml'));
    await tap(tester, find.text('Caja de 24'));
    expect(find.text('24 und'), findsOneWidget);

    await tap(tester, find.text('1'));
    await tester.enterText(find.byKey(const Key('quantity')), '10');
    await tap(tester, find.text('Aceptar'));
    expect(find.text('240 und'), findsOneWidget);

    await tap(tester, find.text('10'));
    await tester.enterText(find.byKey(const Key('quantity')), '1');
    await tap(tester, find.text('Aceptar'));
    await tap(tester, find.byTooltip('Quitar'));
    expect(find.text('Escanea lo que llegó'), findsOneWidget);
    await tap(tester, find.text('Deshacer'));
    expect(find.text('24 und'), findsOneWidget);
  });

  testWidgets('an unknown product registered on the way is counted at once', (tester) async {
    await open(tester);
    await tap(tester, find.text('Entrada'));
    await tap(tester, find.text('Backus'));
    pos.answers['/stock'] = (
      200,
      stockJson([
        ...sampleProducts,
        productJson(8, 'Sublime', barcode: '7501031311309'),
      ], version: 'v2'),
    );
    await scan(tester, '7501031311309');
    expect(pos.feedback.played.first, 'error');
    expect(find.text('Sublime'), findsOneWidget);
    expect(find.text('Código no registrado'), findsNothing);
    expect(find.text('1 und'), findsOneWidget);
  });

  testWidgets('signing out with something unsent warns, and keeps it for its owner', (
    tester,
  ) async {
    await open(tester);
    pos.online = false;
    await countBackus(tester);
    await save(tester);
    await tap(tester, find.bySemanticsLabel('Ver mi perfil, Ana'));
    await tap(tester, find.text('Cerrar sesión'));
    expect(find.textContaining('1 registro que el POS aún no recibe'), findsOneWidget);
    await tap(tester, find.widgetWithText(TextButton, 'Cerrar sesión'));

    final outbox = OutboxRepository(pos.database);
    await tester.runAsync(() async {
      expect((await outbox.nextPending(ana.id))!.status, OutboxStatus.pending);
      expect(await outbox.nextPending(2), isNull, reason: 'another person never sends it');
    });
  });

  testWidgets('fits with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    pos.online = true;
    await open(tester);
    await countBackus(tester);
    await save(tester);
    expect(tester.takeException(), isNull);
  });
}
