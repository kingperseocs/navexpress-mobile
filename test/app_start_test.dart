import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:navexpress_mobile/features/splash/presentation/splash_gate.dart';
import 'package:navexpress_mobile/features/splash/presentation/vending_machine.dart';

import 'support/fake_pos.dart';

Future<void> openLogin(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2340); // Huawei P30
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(FakePos().app());
  await pumpFor(tester, const Duration(seconds: 5));
}

void main() {
  testWidgets('the splash covers the app and then uncovers the login', (tester) async {
    await tester.pumpWidget(FakePos().app());
    await pumpFor(tester, const Duration(milliseconds: 1400));
    expect(find.byType(VendingMachine), findsOneWidget);

    await pumpFor(tester, const Duration(seconds: 4));
    expect(find.byType(VendingMachine), findsNothing);
    expect(find.text('Ingresar'), findsOneWidget);
  });

  testWidgets('the splash waits for the app, and a failed start still ends it', (tester) async {
    Widget gate(Future<void> ready) => MaterialApp(
      key: UniqueKey(),
      home: SplashGate(ready: ready, child: const Text('listo')),
    );

    await tester.pumpWidget(gate(Future.delayed(const Duration(seconds: 6))));
    await pumpFor(tester, const Duration(seconds: 5));
    expect(find.byType(VendingMachine), findsOneWidget);
    await pumpFor(tester, const Duration(seconds: 5));
    expect(find.byType(VendingMachine), findsNothing);

    await tester.pumpWidget(
      gate(Future.delayed(const Duration(milliseconds: 10), () => throw Exception('x'))),
    );
    await pumpFor(tester, const Duration(seconds: 5));
    expect(find.byType(VendingMachine), findsNothing);
  });

  testWidgets('asks for the username and the password', (tester) async {
    await openLogin(tester);
    await tester.tap(find.text('Ingresar'));
    await tester.pump();
    expect(find.text('Escribe tu usuario'), findsOneWidget);
    expect(find.text('Escribe tu contraseña'), findsOneWidget);
  });

  testWidgets('hides the password until asked to show it', (tester) async {
    await openLogin(tester);
    bool hidden() => tester
        .widget<EditableText>(
          find.descendant(
            of: find.byKey(const Key('password')),
            matching: find.byType(EditableText),
          ),
        )
        .obscureText;
    expect(hidden(), isTrue);
    await tester.tap(find.byTooltip('Mostrar contraseña'));
    await tester.pump();
    expect(hidden(), isFalse);
  });

  testWidgets('the login still fits with the keyboard open and large text', (tester) async {
    await openLogin(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: 1000);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
