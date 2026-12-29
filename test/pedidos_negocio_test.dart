import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zammpy_app/modules/orders/components/comun/filtro_fechas.dart';
import 'package:zammpy_app/modules/orders/components/comun/resumen_ventas_card.dart';
import 'package:zammpy_app/modules/orders/components/historial/pedido_historial_tile.dart';
import 'package:zammpy_app/modules/orders/models/pedido_negocio.dart';
import 'package:zammpy_app/modules/orders/utils/formato.dart';

// Pedidos (domicilios) del negocio: el historial y lo vendido.

final _pedidoJson = <String, dynamic>{
  'codigo': 'PED123456789',
  'estado': 'pendiente',
  'total': 45000,
  'valorPagado': null,
  'usrNombre': 'Laura Gómez',
  'usrTelefono': '3001234567',
  'usrDireccion': 'Calle 10 # 5-20',
  'usrDireccionReferencia': 'Casa azul',
  'repartidorCodigo': null,
  'creadoEn': '2026-10-30T14:05:00',
  'items': [
    {
      'productName': 'Hamburguesa',
      'quantity': 2,
      'size': {'label': 'Grande'},
      'extras': [
        {'label': 'Queso'},
      ],
      'grupos': [
        {
          'name': 'Salsas',
          'selectedItems': ['BBQ', 'Ajo'],
        },
      ],
      'priceBreakdown': {'unitPrice': 20000, 'subtotal': 40000},
    },
    {
      'productName': 'Papas',
      'quantity': 1,
      'priceBreakdown': {'subtotal': 5000},
    },
    {
      'productName': 'Gaseosa',
      'quantity': 1,
      'priceBreakdown': {'subtotal': 3000},
    },
  ],
};

Future<void> _montar(WidgetTester tester, Widget child, {double ancho = 390}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(ancho, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  group('formato', () {
    test('precio con separador de miles', () {
      expect(precio(1234567), r'$1.234.567');
      expect(precio(0), r'$0');
      expect(precio(-8000), r'$-8.000');
    });

    test('bogotaHoy usa UTC−5 y no el día del dispositivo', () {
      // 03:00 UTC del 31 = 22:00 del 30 en Bogotá
      expect(bogotaHoy(DateTime.utc(2026, 10, 31, 3)), '2026-10-30');
      expect(bogotaHoy(DateTime.utc(2026, 10, 31, 6)), '2026-10-31');
    });

    test('la jornada de anoche sigue hasta las 2:30 a. m. de Bogotá', () {
      expect(inicioJornada(DateTime.utc(2026, 10, 31, 7, 29)), '2026-10-30'); // 2:29 a. m.
      expect(inicioJornada(DateTime.utc(2026, 10, 31, 7, 31)), '2026-10-31'); // 2:31 a. m.
    });
  });

  group('modelos', () {
    test('pedido del negocio por código, con ítems y opciones', () {
      final p = PedidoNegocio.fromJson(_pedidoJson);
      expect(p.codigo, 'PED123456789');
      expect(p.abierto, isTrue);
      expect(PedidoNegocio.fromJson({..._pedidoJson, 'estado': 'listo'}).abierto, isTrue);
      expect(PedidoNegocio.fromJson({..._pedidoJson, 'estado': 'entregado'}).abierto, isFalse);
      expect(p.items, hasLength(3));
      expect(p.items.first.tamano, 'Grande');
      expect(p.items.first.adiciones, ['Queso']);
      expect(p.items.first.grupos.single, ('Salsas', 'BBQ, Ajo'));
      expect(resumenItems(p.items), '2× Hamburguesa, 1× Papas');
    });

    test('ítems guardados como JSON en texto (pedidos antiguos)', () {
      final items = itemsDePedido('[{"productName":"Arepa","quantity":3}]');
      expect(items.single.nombre, 'Arepa');
      expect(items.single.cantidad, 3);
      expect(itemsDePedido('no es json'), isEmpty);
    });

    test('registrar el pago conserva el resto del pedido', () {
      final p = PedidoNegocio.fromJson(_pedidoJson).conValorPagado(45000);
      expect(p.valorPagado, 45000);
      expect(p.clienteNombre, 'Laura Gómez');
      expect(p.direccionReferencia, 'Casa azul');
    });

  });

  group('widgets', () {
    for (final ancho in [360.0, 1024.0]) {
      testWidgets('historial: un domicilio entregado registra su pago y despliega el detalle ($ancho)', (tester) async {
        await _montar(
          tester,
          PedidoHistorialTile(
            pedido: PedidoNegocio.fromJson({..._pedidoJson, 'estado': 'entregado', 'repartidorNombre': 'Carlos'}),
            onValorPagado: (_) {},
          ),
          ancho: ancho,
        );
        expect(find.text('Registrar pago'), findsOneWidget);
        await tester.tap(find.text('Laura Gómez'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Grande'), findsOneWidget);
        expect(find.textContaining('Casa azul'), findsOneWidget);
        expect(find.textContaining('Lo llevó: Carlos', findRichText: true), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('historial: un cancelado no registra pago', (tester) async {
      await _montar(
        tester,
        PedidoHistorialTile(pedido: PedidoNegocio.fromJson({..._pedidoJson, 'estado': 'cancelado'}), onValorPagado: (_) {}),
      );
      expect(find.text('Registrar pago'), findsNothing);
    });

    testWidgets('resumen y filtro caben en un teléfono estrecho', (tester) async {
      await _montar(
        tester,
        Column(children: [
          const ResumenVentasCard(
            resumen: ResumenVentas(totalVentas: 123456789, totalPedidos: 98765432, totalCuentas: 24691357),
            conMesas: true,
          ),
          FiltroFechas(desde: '2026-10-01', hasta: '2026-10-30', onDesde: (_) {}, onHasta: (_) {}, onBuscar: () {}),
        ]),
        ancho: 320,
      );
      expect(find.text(r'$98.765.432'), findsOneWidget);
      expect(find.textContaining(r'$123.456.789', findRichText: true), findsOneWidget);
      expect(find.text('30 oct 2026'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
