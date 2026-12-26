import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:navexpress_mobile/features/auth/domain/app_user.dart';

import 'support/fake_pos.dart';

const _code = '7501031311309';
final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

void main() {
  late FakePos pos;
  setUp(() => pos = FakePos()..saved = const Session(token: 'tok-1', user: ana));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await pumpFor(tester, const Duration(milliseconds: 600));
  }

  /// Scans an unknown code and opens its form.
  Future<void> openForm(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2312); // Huawei P30 lite
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(pos.app());
    await pumpFor(tester, const Duration(seconds: 5));
    await tap(tester, find.byKey(const Key('open-scanner')));
    pos.scan(_code);
    await pumpFor(tester, const Duration(milliseconds: 300));
    await tap(tester, find.text('Registrar producto'));
  }

  Future<void> fill(WidgetTester tester) async {
    await tester.enterText(find.byKey(const Key('product-name')), ' Chocolate Sublime ');
    await tap(tester, find.byKey(const Key('product-category')));
    await tap(tester, find.text('Chocolates'));
    await tester.enterText(find.byKey(const Key('product-price')), '2,50');
  }

  Future<void> submit(WidgetTester tester) async {
    final button = find.widgetWithText(FilledButton, 'Registrar producto');
    await tester.ensureVisible(button);
    await tap(tester, button);
  }

  testWidgets('registers a new product and the scanner knows it at once', (tester) async {
    pos.photo = _pixel;
    pos.answers['/products'] = (201, {'id': 8, 'barcode': _code});
    await openForm(tester);
    expect(find.text(_code), findsOneWidget);
    await tap(tester, find.byKey(const Key('take-photo')));
    await fill(tester);

    pos.answers['/stock'] = (
      200,
      stockJson([productJson(8, 'Chocolate Sublime', barcode: _code)], version: 'v2'),
    );
    await submit(tester);

    final request = pos.requestsTo('/products').single;
    final form = request.data as FormData;
    expect(request.headers['Authorization'], 'Bearer tok-1');
    expect(Map.fromEntries(form.fields), {
      'barcode': _code,
      'name': 'Chocolate Sublime',
      'categoryId': '6',
      'priceSale': '2.50',
    });
    expect(form.files.single.key, 'photo');
    expect(find.text('Producto registrado'), findsOneWidget);
    expect(find.text('Chocolate Sublime'), findsOneWidget);
    expect(find.text('Código no registrado'), findsNothing);
  });

  testWidgets('says what is missing under each field, without asking the POS', (tester) async {
    await openForm(tester);
    await submit(tester);
    expect(find.text('Escribe el nombre como figura en el empaque.'), findsOneWidget);
    expect(find.text('Elige la categoría.'), findsOneWidget);
    expect(find.text('Escribe el precio al que se vende una unidad.'), findsOneWidget);
    expect(pos.requestsTo('/products'), isEmpty);

    await fill(tester);
    await tester.pump();
    expect(find.text('Elige la categoría.'), findsNothing);
  });

  testWidgets('without connection keeps what was typed, to try again', (tester) async {
    await openForm(tester);
    await fill(tester);
    pos.online = false;
    await submit(tester);
    expect(find.textContaining('Sin conexión con el POS'), findsOneWidget);
    expect(find.text(' Chocolate Sublime '), findsOneWidget);

    pos.online = true;
    pos.answers['/products'] = (201, {'id': 8, 'barcode': _code});
    await submit(tester);
    expect(find.text('Producto nuevo'), findsNothing);
  });

  testWidgets("shows the POS's own reason", (tester) async {
    const reason = 'Ese código de barras ya está registrado en otro producto';
    pos.answers['/products'] = (422, {'code': 'invalid_request', 'error': reason});
    await openForm(tester);
    await fill(tester);
    await submit(tester);
    expect(find.text(reason), findsOneWidget);
  });

  testWidgets('fits with large text and the keyboard open', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openForm(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
