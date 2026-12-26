import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:navexpress_mobile/features/auth/domain/app_user.dart';

import 'support/fake_pos.dart';

void main() {
  late FakePos pos;
  setUp(() => pos = FakePos());

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2312); // Huawei P30 lite
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(pos.app());
    await pumpFor(tester, const Duration(seconds: 5));
  }

  Future<void> signIn(WidgetTester tester) async {
    await tester.enterText(find.byKey(const Key('username')), ' ana ');
    await tester.enterText(find.byKey(const Key('password')), ' clave ');
    await tester.tap(find.text('Ingresar'));
    await pumpFor(tester, const Duration(seconds: 1));
  }

  Future<void> openProfile(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('open-profile')));
    await pumpFor(tester, const Duration(milliseconds: 600));
  }

  const saved = Session(token: 'tok-1', user: ana);

  testWidgets('signs in, and saves the token but never the password', (tester) async {
    await open(tester);
    await signIn(tester);

    expect(find.text('Ana'), findsOneWidget);
    // The username is trimmed; a password may start or end with a space.
    expect(pos.requestsTo('/auth/login').single.data, {'username': 'ana', 'password': ' clave '});
    expect(pos.saved!.toJson(), {'token': 'tok-1', 'user': ana.toJson()});
  });

  testWidgets('shows why the POS refused, and lets them try again', (tester) async {
    await open(tester);
    final accepted = pos.answers['/auth/login']!;
    const refusals = [
      (401, 'invalid_credentials', 'Usuario o contraseña incorrectos.'),
      (403, 'inactive_user', 'Tu usuario está desactivado.'),
      (403, 'role_not_available', 'Tu módulo aún no está disponible en la app.'),
    ];
    for (final (status, code, message) in refusals) {
      pos.answers['/auth/login'] = (status, {'code': code, 'error': message});
      await signIn(tester);
      expect(find.text(message), findsOneWidget);
      expect(pos.saved, isNull);
    }

    pos.answers['/auth/login'] = accepted;
    await signIn(tester);
    expect(find.text('Ana'), findsOneWidget);
  });

  testWidgets('explains a POS that is off or answers nonsense', (tester) async {
    await open(tester);
    pos.online = false;
    await signIn(tester);
    expect(find.textContaining('No se pudo conectar con el POS'), findsOneWidget);

    pos.online = true;
    for (final answer in <(int, Object)>[
      (500, '<html>'),
      (200, {'token': 1}),
    ]) {
      pos.answers['/auth/login'] = answer;
      await signIn(tester);
      expect(find.textContaining('El POS tuvo un problema'), findsOneWidget);
    }
  });

  testWidgets('remembers the session, also without connection', (tester) async {
    pos
      ..saved = saved
      ..online = false;
    await open(tester);
    expect(find.text('Ana'), findsOneWidget);
    expect(pos.saved, isNotNull);
  });

  testWidgets('picks up changes made to the user on the web', (tester) async {
    pos
      ..saved = saved
      ..answers['/auth/me'] = (
        200,
        {
          'user': {...ana.toJson(), 'name': 'Ana Torres', 'role': 'admin'},
        },
      );
    await open(tester);
    expect(pos.requestsTo('/auth/me').single.headers['Authorization'], 'Bearer tok-1');
    expect(find.text('Ana Torres'), findsOneWidget);
    await openProfile(tester);
    expect(find.text('Administrador'), findsOneWidget);
  });

  testWidgets('an ended session goes back to the login and says why', (tester) async {
    pos
      ..saved = saved
      ..answers['/auth/me'] = (401, {'code': 'unauthorized', 'error': 'Tu sesión terminó.'});
    await open(tester);
    expect(find.text('Tu sesión terminó.'), findsOneWidget);
    expect(pos.saved, isNull);
  });

  testWidgets('a very long name and large text fit in the header and profile', (tester) async {
    const longName = 'María de los Ángeles Fernández-Villanueva Huamán Quispe';
    pos
      ..saved = saved
      ..answers['/auth/me'] = (
        200,
        {
          'user': {...ana.toJson(), 'name': longName},
        },
      );
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester);
    expect(find.text(longName), findsOneWidget);
    await openProfile(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('signs out only after confirming, even without connection', (tester) async {
    pos.saved = saved;
    await open(tester);
    expect(find.text('Cerrar sesión'), findsNothing);
    await openProfile(tester);
    await tester.tap(find.text('Cerrar sesión'));
    await pumpFor(tester, const Duration(milliseconds: 500));
    await tester.tap(find.text('Cancelar'));
    await pumpFor(tester, const Duration(milliseconds: 500));
    expect(find.text('Mi perfil'), findsOneWidget);

    pos.online = false;
    await tester.tap(find.text('Cerrar sesión'));
    await pumpFor(tester, const Duration(milliseconds: 500));
    await tester.tap(find.widgetWithText(TextButton, 'Cerrar sesión'));
    await pumpFor(tester, const Duration(seconds: 1));
    expect(find.text('Inicia sesión'), findsOneWidget);
    expect(pos.saved, isNull);
  });
}
