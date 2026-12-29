import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zammpy_app/modules/menu/editor/live/editor_models.dart';
import 'package:zammpy_app/modules/menu/editor/live/requisitos_publicar.dart';
import 'package:zammpy_app/modules/menu/editor/live/tabs/limite_productos_card.dart';
import 'package:zammpy_app/modules/menu/public/edicion/cabecera/publicacion.dart';
import 'package:zammpy_app/shared/confirmar_dialog.dart';

Map<String, dynamic> _json({
  Object? ubicacion = const {'municipioCodigo': 'Rl3hDKCA4bNb'},
  String address = 'Cra 10A #41-24',
  num price = 9000,
  Map<String, dynamic>? subscription,
  int productos = 1,
  bool esPropio = true,
}) => {
  'codigo': 'MenuCodigo01',
  'slug': 'mi-menu',
  'status': 'draft',
  'esPropio': esPropio,
  'ubicacion': ubicacion,
  'subscription': subscription,
  'draft': {
    'info': <String, dynamic>{'name': 'Mi menú', 'logoUrl': 'l', 'bannerUrl': 'b', 'whatsapp': '300', 'address': address},
    'categories': [
      {'codigo': 'c1', 'id': 'c1', 'name': 'Helados'},
    ],
    'products': [
      for (var i = 0; i < productos; i++)
        {'codigo': 'p$i', 'id': 'p$i', 'name': 'Copa $i', 'price': price, 'categoryId': 'c1'},
    ],
  },
};

void main() {
  group('requisitos para publicar (los mismos del backend)', () {
    test('un menú completo no tiene pendientes', () {
      expect(requisitosFaltantes(LiveMenu.fromJson(_json())), isEmpty);
    });

    test('sin municipio o sin dirección pide la ubicación', () {
      for (final j in [_json(ubicacion: null), _json(address: '  ')]) {
        expect(requisitosFaltantes(LiveMenu.fromJson(j)), ['Agrega la ubicación del local (municipio y dirección).']);
      }
    });

    test('la ubicación también se lee del info del menú', () {
      final j = _json(ubicacion: null);
      (j['draft'] as Map)['info']['ubicacion'] = {'municipioCodigo': 'Rl3hDKCA4bNb'};
      expect(requisitosFaltantes(LiveMenu.fromJson(j)), isEmpty);
    });

    test('precio pendiente y dominio ocupado', () {
      final faltan = requisitosFaltantes(LiveMenu.fromJson(_json(price: 0)), slugOcupado: true);
      expect(faltan.length, 2);
      expect(faltan.first, contains('/mi-menu'));
      expect(faltan.last, 'Ponle precio a "Copa 0".');
    });
  });

  group('límite de productos', () {
    Future<void> montar(WidgetTester tester, Map<String, dynamic> j) => tester.pumpWidget(
      MaterialApp(home: Scaffold(body: LimiteProductosCard(menu: LiveMenu.fromJson(j), onCambio: () async {}))),
    );
    Map<String, dynamic> sub({int limite = 2, int extra = 0, String plan = 'basico'}) => {
      'estado': 'ACTIVE',
      'tipoPlan': plan,
      'limiteProductos': limite,
      'limiteProductosTotal': limite + extra,
    };

    testWidgets('alcanzado y superado', (tester) async {
      await montar(tester, _json(subscription: sub(), productos: 2));
      expect(find.text('Límite de productos alcanzado'), findsOneWidget);
      await montar(tester, _json(subscription: sub(), productos: 3));
      expect(find.text('Límite de productos superado'), findsOneWidget);
      expect(find.text('Tienes 3 productos y tu plan permite 2.'), findsOneWidget);
      expect(find.text('Actualizar plan'), findsOneWidget);
    });

    testWidgets('también avisa cuando solo se llenó el cupo con foto', (tester) async {
      await montar(tester, _json(subscription: sub(extra: 20), productos: 2));
      expect(find.text('Límite de productos con foto alcanzado'), findsOneWidget);
      expect(find.textContaining('Puedes agregar 20 más en categorías de solo texto.'), findsOneWidget);
    });

    testWidgets('no aparece si cabe, en la prueba gratis ni sin suscripción; el colaborador no paga', (tester) async {
      for (final j in [
        _json(subscription: sub()),
        _json(subscription: sub(plan: 'trial'), productos: 2),
        _json(),
      ]) {
        await montar(tester, j);
        expect(find.textContaining('Límite de productos'), findsNothing);
      }
      await montar(tester, _json(subscription: sub(), productos: 2, esPropio: false));
      expect(find.text('Límite de productos alcanzado'), findsOneWidget);
      expect(find.text('Actualizar plan'), findsNothing);
    });
  });

  testWidgets('despublicar pide confirmación y cancelar no confirma', (tester) async {
    final respuestas = <bool>[];
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => respuestas.add(await confirmar(context, confirmacionDespublicar)),
          child: const Text('abrir'),
        ),
      ),
    ));
    for (final boton in ['Cancelar', 'Despublicar']) {
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(find.text('¿Despublicar el menú?'), findsOneWidget);
      await tester.tap(find.text(boton));
      await tester.pumpAndSettle();
    }
    expect(respuestas, [false, true]);
  });
}
