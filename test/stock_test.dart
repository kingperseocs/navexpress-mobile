import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:navexpress_mobile/features/auth/domain/app_user.dart';
import 'package:navexpress_mobile/features/stock/presentation/product_card.dart';

import 'support/fake_pos.dart';

void main() {
  late FakePos pos;
  setUp(() => pos = FakePos()..saved = const Session(token: 'tok-1', user: ana));

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2312); // Huawei P30 lite
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(pos.app());
    await pumpFor(tester, const Duration(seconds: 5));
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await pumpFor(tester, const Duration(milliseconds: 600));
  }

  testWidgets('shows the products of the POS as cards', (tester) async {
    await open(tester);
    expect(pos.requestsTo('/stock').single.headers['Authorization'], 'Bearer tok-1');
    expect(find.byType(ProductCard), findsNWidgets(4));
    expect(find.text('48'), findsOneWidget);
    expect(find.text('Sin contar todavía'), findsOneWidget);
    expect(find.textContaining('Actualizado'), findsOneWidget);
  });

  testWidgets('without connection shows the saved copy and says so', (tester) async {
    await open(tester);
    pos.online = false;
    await open(tester);
    expect(find.byType(ProductCard), findsNWidgets(4));
    expect(find.textContaining('Sin conexión · datos de'), findsOneWidget);
  });

  testWidgets('the first download can be retried', (tester) async {
    pos.online = false;
    await open(tester);
    expect(find.text('Falta la primera descarga'), findsOneWidget);
    pos.online = true;
    await tap(tester, find.text('Reintentar'));
    expect(find.byType(ProductCard), findsNWidgets(4));
  });

  testWidgets('changes made on the web arrive on their own', (tester) async {
    await open(tester);
    pos.answers['/stock'] = (
      200,
      stockJson([productJson(1, 'Inca Kola', warehouse: 77)], version: 'v2'),
    );
    await tester.pump(const Duration(minutes: 1));
    await pumpFor(tester, const Duration(milliseconds: 200));
    expect(find.text('77'), findsOneWidget);
    expect(find.byType(ProductCard), findsOneWidget);
  });

  testWidgets('a session ended by the POS goes back to the login', (tester) async {
    await open(tester);
    pos.answers['/stock'] = (401, {'code': 'unauthorized', 'error': 'Tu sesión terminó.'});
    await tester.pump(const Duration(minutes: 1));
    await pumpFor(tester, const Duration(seconds: 1));
    expect(find.text('Tu sesión terminó.'), findsOneWidget);
    expect(pos.saved, isNull);
  });

  testWidgets('asks only for changes once it has a copy', (tester) async {
    await open(tester);
    expect(pos.requestsTo('/stock').single.headers, isNot(contains('X-Catalog-Version')));
    await tester.pump(const Duration(minutes: 1));
    await pumpFor(tester, const Duration(milliseconds: 200));
    expect(pos.requestsTo('/stock').last.headers['X-Catalog-Version'], 'v1');
    expect(find.byType(ProductCard), findsNWidgets(4));
    expect(find.textContaining('Actualizado'), findsOneWidget);
  });

  testWidgets('shows six products and adds more while scrolling', (tester) async {
    pos.answers['/stock'] = (
      200,
      stockJson([for (var i = 10; i < 30; i++) productJson(i, 'Producto $i')]),
    );
    await open(tester);
    expect(find.text('20 productos'), findsOneWidget);
    expect(find.text('Desliza para ver más (6 de 20)', skipOffstage: false), findsOneWidget);
    expect(find.text('Producto 16', skipOffstage: false), findsNothing);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await pumpFor(tester, const Duration(milliseconds: 500));
    expect(find.text('Desliza para ver más (12 de 20)', skipOffstage: false), findsOneWidget);

    for (var i = 0; i < 8; i++) {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await pumpFor(tester, const Duration(milliseconds: 300));
    }
    expect(find.text('Producto 29'), findsOneWidget);
    expect(find.textContaining('Desliza'), findsNothing);
  });

  testWidgets('fills a large screen without having to scroll', (tester) async {
    pos.answers['/stock'] = (
      200,
      stockJson([for (var i = 10; i < 40; i++) productJson(i, 'Producto $i')]),
    );
    await open(tester);
    tester.view.physicalSize = const Size(2400, 4800);
    await pumpFor(tester, const Duration(seconds: 1));
    expect(tester.getBottomLeft(find.byType(ProductCard).last).dy, greaterThan(1600 - 68));
  });

  testWidgets('searches and filters', (tester) async {
    await open(tester);
    await tap(tester, find.text('Por reponer (2)'));
    expect(find.byType(ProductCard), findsNWidgets(2));
    await tester.enterText(find.byKey(const Key('stock-search')), 'agua');
    await tester.pump();
    expect(find.text('Sin resultados'), findsOneWidget);
    await tap(tester, find.text('Quitar filtros'));
    expect(find.byType(ProductCard), findsNWidgets(4));
  });

  testWidgets('a card opens the product with every place and its packs', (tester) async {
    await open(tester);
    await tap(tester, find.text('Inca Kola 500 ml'));
    expect(find.text('Máquina 1'), findsOneWidget);
    expect(find.text('Caja'), findsOneWidget);
    expect(find.text('24 und'), findsOneWidget);
  });

  testWidgets('every tab of the bar opens', (tester) async {
    await open(tester);
    for (final (tab, title) in [('Entrada', '¿Quién llegó?'), ('Salida', 'Salidas')]) {
      await tap(tester, find.text(tab));
      expect(find.text(title), findsOneWidget);
    }
    await tap(tester, find.text('Pendientes'));
    expect(find.text('Nada pendiente'), findsOneWidget);
    await tap(tester, find.text('Stock'));
    expect(find.byType(ProductCard), findsNWidgets(4));
  });

  testWidgets('scans units and boxes, once while held in front', (tester) async {
    await open(tester);
    await tap(tester, find.byKey(const Key('open-scanner')));
    expect(find.text('Apunta al código de barras'), findsOneWidget);

    pos.scan('7750885004138');
    pos.scan('7750885004138');
    await tester.pump();
    expect(pos.feedback.played, ['ok']);
    expect(find.text('Inca Kola 500 ml'), findsOneWidget);
    expect(find.text('3 und'), findsOneWidget);

    pos.scan('17750885004135');
    await tester.pump();
    expect(find.text('Caja de 24 und'), findsOneWidget);
    expect(find.text('Leídos antes'), findsOneWidget);
  });

  testWidgets('scans without connection', (tester) async {
    await open(tester);
    pos.online = false;
    await open(tester);
    await tap(tester, find.byKey(const Key('open-scanner')));
    pos.scan('7750885004138');
    await tester.pump();
    expect(find.text('Inca Kola 500 ml'), findsOneWidget);
  });

  testWidgets('an unknown code asks the POS again, in case it is new', (tester) async {
    await open(tester);
    await tap(tester, find.byKey(const Key('open-scanner')));
    pos.scan('4006381333931');
    await pumpFor(tester, const Duration(milliseconds: 200));
    expect(pos.feedback.played, ['error']);
    expect(find.text('Código no registrado'), findsOneWidget);

    pos.answers['/stock'] = (
      200,
      stockJson([
        productJson(8, 'Lapicero', barcode: '4006381333931', warehouse: 5),
      ], version: 'v2'),
    );
    pos.scan('96385074');
    pos.scan('4006381333931');
    await pumpFor(tester, const Duration(milliseconds: 200));
    expect(find.text('Lapicero'), findsOneWidget);
  });

  testWidgets('the scanner can hand over to searching by hand', (tester) async {
    await open(tester);
    await tap(tester, find.byKey(const Key('open-scanner')));
    await tap(tester, find.text('Buscar a mano'));
    final field = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('stock-search')),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.focusNode.hasFocus, isTrue);
  });

  testWidgets('everything fits with large text and long names', (tester) async {
    pos.answers['/stock'] = (
      200,
      stockJson([
        productJson(
          1,
          'Bebida rehidratante sabor tropical edición especial de verano 750 ml',
          category: (1, 'Bebidas rehidratantes y energizantes', null),
          barcode: '7750885004138',
          warehouse: 12345,
          store: 9999,
        ),
      ]),
    );
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester);
    expect(tester.takeException(), isNull);
    await tap(tester, find.byKey(const Key('open-scanner')));
    pos.scan('7750885004138');
    await tester.pump();
    await tap(tester, find.text('12345 und'));
    expect(tester.takeException(), isNull);
  });
}
