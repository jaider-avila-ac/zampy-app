import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:zammpy_app/context/auth_context.dart';
import 'package:zammpy_app/modules/auth/components/boton_google.dart';
import 'package:zammpy_app/modules/auth/components/exige_terminos.dart';
import 'package:zammpy_app/modules/auth/hooks/use_register_form.dart';
import 'package:zammpy_app/services/auth_service.dart';
import 'package:zammpy_app/services/google_auth_service.dart';
import 'package:zammpy_app/shared/location_cascade_input.dart';

const _aviso = 'Marca la casilla para continuar: sin tu autorización no podemos guardar tus datos.';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  Future<AuthContext> antigua(WidgetTester tester) async {
    final auth = AuthContext();
    await auth.login({'token': 't', 'email': 'a@b.co', 'requiereTerminos': true});
    await tester.pumpWidget(MaterialApp(
      home: const Scaffold(body: Text('inicio')),
      builder: (_, child) => ExigeTerminos(auth: auth, child: child!),
    ));
    return auth;
  }

  testWidgets('quien ya tenía cuenta los acepta una vez y sigue donde estaba', (tester) async {
    final pedidos = <http.Request>[];
    await http.runWithClient(() async {
      final auth = await antigua(tester);
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);

      await tester.tap(find.text('Continuar'));
      await tester.pump();
      expect(find.text(_aviso), findsOneWidget);
      expect(pedidos, isEmpty);

      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      expect(find.text(_aviso), findsNothing);
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();

      expect(pedidos.single.method, 'PUT');
      expect(pedidos.single.url.path, '/api/v1/user/me/terminos');
      expect(auth.requiereTerminos, isFalse);
      expect(find.text('Antes de seguir'), findsNothing);
      expect(find.text('inicio'), findsOneWidget);
    }, () => MockClient((r) async {
          pedidos.add(r);
          return http.Response('', 204);
        }));
  });

  testWidgets('si no los acepta puede cerrar sesión', (tester) async {
    await http.runWithClient(() async {
      final auth = await antigua(tester);
      await tester.tap(find.text('Cerrar sesión'));
      await tester.pumpAndSettle();
      expect(auth.isLoggedIn, isFalse);
      expect(find.text('Antes de seguir'), findsNothing);
    }, () => MockClient((_) async => http.Response('', 204)));
  });

  testWidgets('en una pantalla pequeña con letra grande cabe todo', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await antigua(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el diálogo de Google no deja seguir sin marcar', (tester) async {
    bool? resultado;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (c) => TextButton(onPressed: () async => resultado = await pedirTerminos(c), child: const Text('abrir')),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Crear mi cuenta'));
    await tester.pumpAndSettle();
    expect(find.text(_aviso), findsOneWidget);
    expect(resultado, isNull);
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.text('Crear mi cuenta'));
    await tester.pumpAndSettle();
    expect(resultado, isTrue);
  });

  group('Google', () {
    final enviados = <bool>[];
    // el servidor: cuenta nueva, exige la casilla
    MockClient servidor() => MockClient((r) async {
          final acepta = jsonDecode(r.body)['aceptaTerminos'] as bool;
          enviados.add(acepta);
          return acepta ? http.Response('{"token":"t"}', 200) : http.Response('{"message":"falta"}', 428);
        });
    setUp(enviados.clear);

    test('cuenta nueva: pregunta y vuelve a intentar con la misma cuenta', () => http.runWithClient(() async {
          final data = await GoogleAuthService.entrarConToken('id', pedirTerminos: () async => true);
          expect(data?['token'], 't');
          expect(enviados, [false, true]);
        }, servidor));

    test('si no acepta no se crea nada', () => http.runWithClient(() async {
          expect(await GoogleAuthService.entrarConToken('id', pedirTerminos: () async => false), isNull);
          expect(enviados, [false]);
        }, servidor));

    test('otro error no pregunta', () => http.runWithClient(() async {
          await expectLater(
            GoogleAuthService.entrarConToken('id', pedirTerminos: () async => fail('no debe preguntar')),
            throwsA(isA<AuthServiceException>()),
          );
        }, () => MockClient((_) async => http.Response('{"message":"USE_PASSWORD"}', 409))));
  });

  test('crear cuenta sin la casilla no envía nada', () => http.runWithClient(() async {
        final form = UseRegisterForm()
          ..nombreCtrl.text = 'Ana'
          ..emailCtrl.text = 'a@b.co'
          ..passwordCtrl.text = 'Secreta-1'
          ..setUbicacion(const LocationCascadeValue(paisCodigo: 'CO', municipioCodigo: 'm'));
        expect(form.aceptaTerminos, isFalse);
        expect(await form.submit(), isNull);
        expect(form.faltanTerminos, isTrue);
        form.setAceptaTerminos(true);
        expect(form.faltanTerminos, isFalse);
        form.dispose();
      }, () => MockClient((_) async => fail('no debe enviar'))));
}
