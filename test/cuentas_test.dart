import 'package:flutter/material.dart' hide MenuTheme;
import 'package:flutter_test/flutter_test.dart';
import 'package:zammpy_app/modules/menu/public/models/public_menu_model.dart';
import 'package:zammpy_app/modules/orders/components/comun/hoja_formulario.dart';
import 'package:zammpy_app/modules/orders/components/cuentas/adicion_sheet.dart';
import 'package:zammpy_app/modules/orders/components/cuentas/corregir_valor_sheet.dart';
import 'package:zammpy_app/modules/orders/components/cuentas/cuenta_tile.dart';
import 'package:zammpy_app/modules/orders/components/cuentas/mesas_abiertas.dart';
import 'package:zammpy_app/modules/orders/components/cuentas/pago_cuenta_sheet.dart';
import 'package:zammpy_app/modules/orders/components/cuentas/ventas_por_mesero.dart';
import 'package:zammpy_app/modules/orders/models/cuenta_mesa.dart';
import 'package:zammpy_app/modules/orders/models/pago_nuevo.dart';
import 'package:zammpy_app/modules/orders/utils/adiciones.dart';

// Cuentas de mesa: lo que valen, el historial de las cerradas, los pagos, las correcciones y las adiciones.

final _cuentaJson = <String, dynamic>{
  'codigo': 'ORD1',
  'mesaCodigo': 'MES1',
  'mesaNombre': 'Mesa 4',
  'referencia': 'Juan',
  'meseroNombre': 'Pedro',
  'estado': 'cerrada',
  'cerradaEn': '2026-10-30T12:00:00',
  'total': 60000,
  'totalEnCurso': 52000,
  'totalAjustes': 8000,
  'totalPagado': 52000,
  'saldoPendiente': 8000,
  'rondas': [
    {
      'codigo': 'RON1',
      'estado': 'entregado',
      'total': 52000,
      'nota': 'Sin cebolla',
      'items': [
        {'codigo': 'ITE1', 'prodCodigo': 'PRO1', 'cantidad': 2, 'prodNombre': 'Bandeja', 'detalle': 'Grande', 'precioUnit': 26000},
      ],
    },
  ],
  'ajustes': [
    {'tipo': 'CARGO', 'valor': 8000, 'motivo': 'Faltó un jugo', 'actorNombre': 'Ana'},
  ],
  'pagos': [
    {'tipo': 'ABONO', 'medio': 'EFECTIVO', 'valor': 52000, 'actorNombre': 'Pedro'},
  ],
};

CuentaMesa _cuenta([Map<String, dynamic> cambios = const {}]) => CuentaMesa.fromJson({..._cuentaJson, ...cambios});

/// Abre la hoja como en la app, para comprobar también que se cierra al guardar.
Future<void> _abrir(WidgetTester tester, Widget hoja, {double ancho = 360}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(ancho, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(body: Builder(builder: (c) => TextButton(onPressed: () => mostrarHoja(c, hoja), child: const Text('abrir')))),
  ));
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
}

Future<void> _montar(WidgetTester tester, Widget child, {double ancho = 360}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(ancho, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: child))));
}

final _catalogo = PublicMenuData.fromRoot({
  'published': {
    'info': {'name': 'Asadero'},
    'categories': [
      {'id': 'CAT1', 'name': 'Platos'},
    ],
    'products': [
      {
        'id': 'PRO1',
        'name': 'Bandeja',
        'categoryId': 'CAT1',
        'price': 26000,
        'extras': [
          {'id': 'EXT1', 'label': 'Huevo', 'price': 2000},
          {'id': 'EXT2', 'label': 'Limón', 'price': 0},
        ],
        'grupoIds': ['GRU1', 'GRU2'],
      },
      {'id': 'PRO2', 'name': 'Jugo', 'categoryId': 'CAT1', 'price': 5000},
    ],
    'grupos': [
      {
        'id': 'GRU1',
        'name': 'Carnes',
        'seleccionModo': 'fijo',
        'seleccionMax': 1,
        'items': [
          {'name': 'Chorizo', 'price': 4000},
          {'name': 'Costilla', 'price': 6000},
        ],
      },
      {
        'id': 'GRU2',
        'name': 'Alérgenos',
        'informativo': true,
        'items': [
          {'name': 'Gluten', 'price': 1000},
        ],
      },
    ],
  },
});

void main() {
  test('cuenta abierta: vale también lo que aún no se ha servido', () {
    expect(_cuenta().valor, 60000);
    final abierta = _cuenta({'estado': 'abierta', 'total': 10000, 'totalPagado': 70000});
    expect(abierta.valor, 60000); // 52.000 en curso + 8.000 de correcciones
    expect(abierta.falta, -10000);
  });

  test('un pedido listo sigue abierto; entregado o cancelado, no', () {
    bool abierta(String e) => RondaCuenta.fromJson({'codigo': 'R', 'estado': e}).abierta;
    expect(['pendiente', 'en_proceso', 'listo'].every(abierta), isTrue);
    expect(abierta('entregado') || abierta('cancelado'), isFalse);
  });

  group('adiciones', () {
    final plato = _cuenta().rondas.single.items.single;

    test('solo opciones con precio, sin grupos informativos', () {
      final s = adicionesDelPlato(plato, _catalogo);
      expect(s.map((x) => x.nombre), ['Adiciones', 'Carnes']);
      expect(s.first.opciones.map((o) => o.nombre), ['Huevo']);
      expect(s.last.tope, 1);
    });

    test('sin catálogo, a otra adición o a algo fuera del menú no se le agrega nada', () {
      expect(adicionesDelPlato(plato, null), isEmpty);
      expect(adicionesDelPlato(ItemRonda.fromJson({'codigo': 'I', 'prodCodigo': 'PRO1', 'adicionDe': 'ITE1'}), _catalogo), isEmpty);
      expect(adicionesDelPlato(ItemRonda.fromJson({'codigo': 'I', 'prodNombre': 'Torta'}), _catalogo), isEmpty);
    });

    testWidgets('se elige, respeta el tope, suma por cantidad y se envía una sola vez', (tester) async {
      final enviados = <(String, List<Map<String, dynamic>>)>[];
      await _abrir(
        tester,
        AdicionSheet(plato: plato, secciones: adicionesDelPlato(plato, _catalogo), onAgregar: (id, items) async => enviados.add((id, items))),
      );
      expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
      await tester.tap(find.text('Huevo'));
      await tester.tap(find.text('Chorizo'));
      await tester.tap(find.text('Costilla')); // pasa el tope: no entra
      await tester.tap(find.byTooltip('Agregar uno'));
      await tester.pump();
      expect(find.text(r'Agregar · $12.000'), findsOneWidget);
      await tester.tap(find.text(r'Agregar · $12.000'));
      await tester.pumpAndSettle();
      expect(find.byType(AdicionSheet), findsNothing);
      final item = enviados.single.$2.single;
      expect(item, {
        'adicionDe': 'ITE1',
        'quantity': 2,
        'extras': [{'id': 'EXT1'}],
        'grupos': [{'id': 'GRU1', 'selectedItems': ['Chorizo']}],
      });
    });
  });

  group('pago', () {
    testWidgets('sugiere lo que falta y no deja pasarse', (tester) async {
      final pagos = <PagoNuevo>[];
      await _abrir(tester, PagoCuentaSheet(cuenta: _cuenta(), onGuardar: (p) async => pagos.add(p)));
      expect(find.text(r'Falta por pagar $8.000'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), '9000');
      await tester.tap(find.text('Guardar'));
      await tester.pump();
      expect(find.text(r'No puede ser más de $8.000.'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), '5.000'); // el punto de miles no lo vuelve 5
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      expect(pagos.single.toJson()..remove('requestId'), {'tipo': 'ABONO', 'medio': 'EFECTIVO', 'valor': 5000});
      expect(find.byType(PagoCuentaSheet), findsNothing);
    });

    testWidgets('si se pagó de más es una devolución y pide el motivo', (tester) async {
      final pagos = <PagoNuevo>[];
      await _abrir(tester, PagoCuentaSheet(cuenta: _cuenta({'saldoPendiente': -3000}), onGuardar: (p) async => pagos.add(p)));
      expect(find.text('Registrar devolución'), findsOneWidget);
      await tester.tap(find.text('Guardar'));
      await tester.pump();
      expect(find.text('Escribe el motivo (mínimo 5 letras).'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).last, 'Pagó dos veces');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      expect(pagos.single.devolucion, isTrue);
      expect(pagos.single.motivo, 'Pagó dos veces');
    });

    testWidgets('si falla, la hoja sigue abierta con el error y se reintenta con el mismo código', (tester) async {
      final ids = <String>[];
      await _abrir(
        tester,
        PagoCuentaSheet(
          cuenta: _cuenta(),
          onGuardar: (p) async {
            ids.add(p.requestId);
            if (ids.length == 1) throw Exception('sin red');
          },
        ),
      );
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      expect(find.text('No se pudo guardar. Intenta de nuevo.'), findsOneWidget);
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      expect(ids.toSet(), hasLength(1)); // no se registra dos veces
      expect(find.byType(PagoCuentaSheet), findsNothing);
    });
  });

  testWidgets('corregir valor dice cuánto se suma o se descuenta', (tester) async {
    await _abrir(tester, CorregirValorSheet(menu: 'MEN1', cuenta: _cuenta()));
    expect(find.text(r'Mesa 4 · ahora vale $60.000'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, '55000');
    await tester.pump();
    expect(find.text(r'Se descuentan $5.000'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, '60000');
    await tester.tap(find.text('Guardar'));
    await tester.pump();
    expect(find.text('Ya vale eso.'), findsOneWidget);
  });

  for (final ancho in [320.0, 1024.0]) {
    testWidgets('cuenta cerrada: se despliega y se puede corregir ($ancho)', (tester) async {
      var corregida = false;
      await _montar(tester, CuentaTile(menu: 'm', cuenta: _cuenta(), onCorregir: () => corregida = true, onPago: () {}), ancho: ancho);
      await tester.tap(find.text('Mesa 4 · Juan'));
      await tester.pumpAndSettle();
      expect(find.text('Nota: Sin cebolla'), findsOneWidget);
      expect(find.text('Cargo · Faltó un jugo'), findsOneWidget);
      expect(find.text('Abono · Efectivo'), findsOneWidget);
      expect(find.text('Conciliar saldo'), findsOneWidget);
      await tester.tap(find.text('Corregir valor'));
      expect(corregida, isTrue);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('sin saldo no se ofrece conciliar', (tester) async {
    await _montar(tester, CuentaTile(menu: 'm', cuenta: _cuenta({'saldoPendiente': 0}), onCorregir: () {}, onPago: () {}));
    await tester.tap(find.text('Mesa 4 · Juan'));
    await tester.pumpAndSettle();
    expect(find.text('Conciliar saldo'), findsNothing);
    expect(find.text('Saldo pendiente'), findsNothing);
  });

  testWidgets('mesas abiertas suma lo que va; las ventas por mesero solo con dos o más', (tester) async {
    final abierta = _cuenta({'estado': 'abierta'});
    await _montar(
      tester,
      Column(children: [
        MesasAbiertas(cuentas: [abierta, abierta], onAtender: () {}),
        const VentasPorMesero(ventas: [VentaMesero('U1', 'Pedro', 60000)]),
      ]),
      ancho: 320,
    );
    expect(find.text('2 cuentas abiertas ahora'), findsOneWidget);
    expect(find.text(r'$120.000'), findsOneWidget);
    expect(find.text('Ventas por mesero'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
