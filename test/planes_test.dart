import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:zammpy_app/context/auth_context.dart';
import 'package:zammpy_app/modules/menu/editor/club/club_page.dart';
import 'package:zammpy_app/modules/subscription/components/planes/tarjeta_plan.dart';
import 'package:zammpy_app/modules/subscription/components/resumen_del_pago.dart';
import 'package:zammpy_app/modules/subscription/pages/planes_page.dart';
import 'package:zammpy_app/modules/subscription/utils/estado_suscripcion.dart';
import 'package:zammpy_app/modules/subscription/utils/plan_vista.dart';

Map<String, dynamic> _plan(String nombre, double usd, int centavos, int productos, int categorias, int mesas) => {
      'nombre': nombre, 'precioUsd': usd, 'centavos': centavos, 'limite': productos, 'limiteCategorias': categorias,
      'limiteColaboradores': 10, 'limiteMesas': mesas, 'limiteMeseros': mesas > 0 ? 5 : 0, 'limiteRepartidores': 5,
      'pedidosHabilitados': true, 'cuentasSeparadas': mesas > 0, 'puntosHabilitados': mesas > 0, 'beneficios': <String>[],
    };

final _precio = {
  'tasa': {'valor': 3419.64},
  'planes': {
    'trial': {'duracionMinutos': 21600},
    'basico': _plan('Plan Basico', 6.99, 2390328, 30, 10, 0),
    'avanzado': _plan('Plan Avanzado', 10.99, 3758184, 120, 30, 20),
    'premium': _plan('Plan Premium', 17.99, 6151932, 220, 60, 20),
  },
};

final _compat = [
  {'plan': 'basico', 'compatible': false, 'excesos': [{'recurso': 'productos', 'etiqueta': 'productos', 'actual': 45, 'limite': 30}]},
  {'plan': 'avanzado', 'compatible': true, 'excesos': []},
  {'plan': 'premium', 'compatible': true, 'excesos': []},
];

Future<void> _abrir(WidgetTester tester, {required Size tamano, Object? sub, double letra = 1, required Future<void> Function() prueba}) async {
  tester.view.physicalSize = tamano;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = letra;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await http.runWithClient(() async {
    final router = GoRouter(initialLocation: '/menus/m/planes', routes: [
      GoRoute(path: '/menus/m/planes', builder: (_, _) => const PlanesPage(menuId: 'm')),
      GoRoute(path: '/menus/m', builder: (_, _) => const Scaffold(body: Text('el menú'))),
      GoRoute(path: '/billing/m/checkout', builder: (_, s) => Scaffold(body: Text('pagar ${s.uri.query}'))),
    ]);
    await tester.pumpWidget(ChangeNotifierProvider(create: (_) => AuthContext(), child: MaterialApp.router(routerConfig: router)));
    await tester.pumpAndSettle();
    await prueba();
  }, () => MockClient((r) async {
        final p = r.url.path;
        final cuerpo = p.endsWith('/precio') ? _precio : p.endsWith('/compatibilidad') ? _compat : sub;
        return http.Response.bytes(utf8.encode(jsonEncode(cuerpo)), 200, headers: {'content-type': 'application/json; charset=utf-8'});
      }));
}

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  for (final ancho in [320.0, 900.0]) {
    testWidgets('pagar o renovar ($ancho): la misma tarjeta del plan, solo para leer, y el valor que se cobra', (tester) async {
      tester.view.physicalSize = Size(ancho, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final planes = PlanVista.dePago(_precio, vencida: true, usdContratado: 9.99);
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(
        child: ResumenDelPago(plan: planes[1], resumen: planes[1].resumen(planes[0]), precio: 'COP 34.000', tipo: 'renovacion'),
      ))));
      expect(find.byType(TarjetaPlan), findsOneWidget);
      expect(find.textContaining('9.99', findRichText: true), findsOneWidget); // el precio contratado, no el de hoy
      for (final texto in ['Avanzado', 'Renovación', '120 productos', '5 meseros', 'COP 34.000']) {
        expect(find.text(texto), findsOneWidget);
      }
      expect(find.byIcon(Icons.check_circle), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('propone el plan en el que cabe el menú y deja cambiarlo antes de pagar', (tester) async {
    await _abrir(tester, tamano: const Size(390, 2600), prueba: () async {
      expect(find.text('Probar 15 días gratis'), findsOneWidget);
      expect(find.text('Le alcanza a tu menú'), findsOneWidget);
      expect(find.textContaining('Tienes 45 productos y permite 30'), findsOneWidget);
      expect(find.text(r'$10.99 USD al mes'), findsNWidgets(2)); // en su tarjeta y en la barra
      expect(find.textContaining('COP'), findsNothing);
      expect(find.textContaining('olombia'), findsNothing);

      // no cabe: tocarlo no lo elige
      await tester.tap(find.text('Tu carta digital y tus domicilios'));
      await tester.pumpAndSettle();
      expect(find.text(r'$10.99 USD al mes'), findsNWidgets(2));

      await tester.tap(find.text('Lo mismo que Avanzado, para cartas más grandes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(find.text('pagar tipo=checkout&plan=premium'), findsOneWidget);
    });
  });

  testWidgets('vencida: solo su plan, al precio contratado', (tester) async {
    await _abrir(tester, tamano: const Size(390, 1400),
        sub: {'estado': 'PAST_DUE', 'tipoPlan': 'avanzado', 'trialUsado': true, 'precioActualUsd': 9.99, 'precioActualCentavos': 3416220},
        prueba: () async {
      expect(find.text('Compara los planes'), findsNothing);
      expect(find.text(r'$9.99 USD al mes'), findsNWidgets(2));
      await tester.tap(find.text('Renovar'));
      await tester.pumpAndSettle();
      expect(find.text('pagar tipo=renovacion'), findsOneWidget);
    });
  });

  testWidgets('quien ya tiene un plan al día vuelve a su menú', (tester) async {
    await _abrir(tester, tamano: const Size(390, 844), sub: {'estado': 'ACTIVE', 'tipoPlan': 'basico'}, prueba: () async {
      expect(find.text('el menú'), findsOneWidget);
    });
  });

  for (final (tamano, letra) in [(const Size(320, 3200), 1.4), (const Size(1024, 1500), 1.0), (const Size(1280, 1400), 1.3)]) {
    testWidgets('cabe en ${tamano.width.toInt()} con letra $letra', (tester) async {
      await _abrir(tester, tamano: tamano, letra: letra, prueba: () async => expect(tester.takeException(), isNull));
    });
  }

  test('nunca se ve el código del estado', () {
    for (final codigo in ['ACTIVE', 'PAST_DUE', 'PAYMENT_REMINDER', 'WAITING_ACTIVATION', 'SUSPENDED', 'CANCELED', 'OTRO']) {
      expect(EstadoSuscripcion.de(codigo).nombre, isNot(contains('_')));
      expect(EstadoSuscripcion.de(codigo).nombre, isNot(codigo));
    }
    expect(EstadoSuscripcion.de('ACTIVE', esPrueba: true).nombre, 'Prueba gratis');
  });

  testWidgets('si el servidor dice que el plan no trae el club, se ofrece en vez de mostrar un error', (tester) async {
    await http.runWithClient(() async {
      final auth = AuthContext();
      await auth.login({'token': 't', 'email': 'a@b.co'});
      await tester.pumpWidget(ChangeNotifierProvider.value(value: auth, child: const MaterialApp(home: ClubPage(codigo: 'm'))));
      await tester.pumpAndSettle();
      expect(find.text('Haz que tus clientes vuelvan'), findsOneWidget);
      expect(find.text('Ver mi plan'), findsOneWidget);
      expect(find.textContaining('El plan actual no incluye'), findsNothing);
    }, () => MockClient((r) async => r.url.path.contains('/club')
        ? http.Response('{"message":"El plan actual no incluye el club de puntos."}', 402)
        : http.Response('{"id":"m","codigo":"m","nombre":"Caprichos","slug":"caprichos","esPropio":true,"miRol":"propietario"}', 200)));
  });
}
