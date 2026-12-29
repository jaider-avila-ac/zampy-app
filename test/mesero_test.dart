import 'package:flutter/material.dart' hide MenuTheme;
import 'package:flutter_test/flutter_test.dart';
import 'package:zammpy_app/modules/menu/public/components/hoja_orden.dart';
import 'package:zammpy_app/modules/menu/public/hooks/orden.dart';
import 'package:zammpy_app/modules/menu/public/models/public_menu_model.dart';
import 'package:zammpy_app/modules/mesero/components/mesa_card.dart';
import 'package:zammpy_app/modules/mesero/components/panel/cabecera_mesa.dart';
import 'package:zammpy_app/modules/mesero/components/panel/fuera_del_menu_sheet.dart';
import 'package:zammpy_app/modules/mesero/components/panel/pie_cuenta.dart';
import 'package:zammpy_app/modules/mesero/components/panel/ronda_card.dart';
import 'package:zammpy_app/context/notificacion_context.dart';
import 'package:zammpy_app/modules/mesero/components/qr/cupo_sheet.dart';
import 'package:zammpy_app/modules/mesero/components/qr/qr_mesa.dart';
import 'package:zammpy_app/modules/mesero/hooks/solicitudes_acceso.dart';
import 'package:zammpy_app/modules/mesero/utils/estado_ronda.dart';
import 'package:zammpy_app/modules/mesero/utils/tomar_orden.dart';
import 'package:zammpy_app/modules/orders/models/cuenta_mesa.dart';
import 'package:zammpy_app/modules/orders/models/mesa.dart';
import 'package:zammpy_app/modules/orders/utils/order_items.dart';

// La vista del mesero: las mesas, la cuenta, el QR y la orden.

Future<void> _montar(WidgetTester tester, Widget child, {double ancho = 390}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(ancho, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: child))));
}

Map<String, dynamic> _item(String nombre, num precio) => {
      'productId': nombre,
      'productName': nombre,
      'unitPrice': precio,
      'quantity': 1,
      'ingredientIds': <String>[],
      'extraIds': <String>[],
      'grupos': <String, dynamic>{},
    };

CuentaMesa _cuenta({num saldo = 0, List<Map<String, dynamic>> rondas = const []}) => CuentaMesa.fromJson({
      'codigo': 'ORD1',
      'mesaCodigo': 'MES1',
      'mesaNombre': 'Mesa 1',
      'estado': 'abierta',
      'totalEnCurso': 30000,
      'totalPagado': 30000 - saldo,
      'saldoPendiente': saldo,
      'rondas': rondas,
    });

void main() {
  group('destino de la orden', () {
    test('se lee de la URL y vuelve a armarla', () {
      final d = DestinoOrden.deQuery({'mesa': 'MES1', 'mesaNombre': 'Terraza', 'nuevaCuenta': '1'})!;
      expect(d.nuevaCuenta, isTrue);
      expect(d.cuentaCodigo, isNull);
      final url = Uri.parse(urlTomarOrden('mi-menu', d));
      expect(url.path, '/menu/mi-menu');
      expect(url.queryParameters, {'mesa': 'MES1', 'mesaNombre': 'Terraza', 'nuevaCuenta': '1'});
      expect(DestinoOrden.deQuery({'producto': 'X'}), isNull);
    });

    test('tras enviar, las siguientes rondas van a esa cuenta y no abren otra', () {
      const d = DestinoOrden(mesaCodigo: 'MES1', mesaNombre: 'Mesa 1', nuevaCuenta: true);
      final siguiente = d.conCuenta('ORD9');
      expect(siguiente.nuevaCuenta, isFalse);
      expect(siguiente.cuentaCodigo, 'ORD9');
    });
  });

  test('lo que se dice de cada mesa', () {
    String de({int activos = 0, int listos = 0, int cuentas = 0, bool otro = false}) => situacionMesa(Mesa(
        codigo: 'M', nombre: 'Mesa 1', pedidosActivos: activos, pedidosListos: listos, cuentasAbiertas: cuentas, abiertaPorOtro: otro, atendidaPor: 'Ana'));
    expect(de(), 'Libre');
    expect(de(cuentas: 1), 'Cuenta abierta');
    expect(de(cuentas: 1, activos: 1), '1 pedido por entregar');
    expect(de(cuentas: 1, activos: 3, listos: 2), '2 pedidos listos');
    expect(de(cuentas: 1, activos: 3, listos: 2, otro: true), 'La atiende Ana');
  });

  test('primero lo que hay que llevar, al final lo cancelado', () {
    final rondas = [
      for (final e in ['cancelado', 'entregado', 'pendiente', 'listo', 'en_proceso']) RondaCuenta(estado: e, total: 0),
    ];
    expect(enOrdenDeAtencion(rondas).map((r) => r.estado), ['listo', 'pendiente', 'en_proceso', 'entregado', 'cancelado']);
  });

  test('piden acceso: solo de este menú, y deja de verse al activar la mesa', () {
    final avisos = _Avisos();
    final s = SolicitudesAcceso(avisos, 'MEN1');
    const mesa = Mesa(codigo: 'M', nombre: 'Mesa 1');
    const activa = Mesa(codigo: 'M', nombre: 'Mesa 1', qrActivo: QrActivo(personas: 0, cupo: 4));
    avisos.llega('MESA_SOLICITA_ACCESO', 'OTRO');
    avisos.llega('PEDIDO_NUEVO', 'MEN1');
    expect(s.pide(mesa), isFalse);
    avisos.llega('MESA_SOLICITA_ACCESO', 'MEN1');
    expect(s.pide(mesa), isTrue);
    s.alActualizar([activa]);
    expect(s.pide(activa), isFalse);
    expect(s.pide(mesa), isFalse); // al bloquearla otra vez no reaparece el aviso viejo
    s.dispose();
  });

  test('la orden suma la misma configuración, cambia cantidades y quita', () {
    final o = Orden();
    o.agregar(_item('Arepa', 5000));
    o.agregar(_item('Arepa', 5000));
    o.agregar(_item('Jugo', 4000));
    expect(o.items, hasLength(2));
    expect(o.cantidad, 3);
    expect(o.total, 14000);
    final arepa = o.items.first;
    o.cambiarCantidad(buildOrderItemKey(arepa), -2); // llega a 0: se quita
    expect(o.items, hasLength(1));
    o.dispose();
  });

  group('widgets', () {
    testWidgets('la mesa que atiende otro no se abre, pero sí se le activa el QR', (tester) async {
      var abierta = false, activada = false;
      await _montar(
        tester,
        SizedBox(
          width: 160,
          child: MesaCard(
            mesa: const Mesa(codigo: 'M', nombre: 'Mesa con nombre largo', cuentasAbiertas: 1, abiertaPorOtro: true, atendidaPor: 'Ana'),
            pideAcceso: true,
            onElegir: () => abierta = true,
            onActivar: () => activada = true,
          ),
        ),
      );
      await tester.tap(find.text('Mesa con nombre largo'));
      expect(abierta, isFalse);
      await tester.tap(find.text('Piden acceso'));
      expect(activada, isTrue);
      expect(tester.takeException(), isNull);
    });

    RondaCard ronda(String estado, {ValueChanged<String>? onEstado, VoidCallback? onCancelar, String? actualizando}) => RondaCard(
          ronda: RondaCuenta.fromJson({
            'codigo': 'R1',
            'estado': estado,
            'total': 12000,
            'persona': 'Laura',
            'items': [
              {'codigo': 'I1', 'cantidad': 2, 'prodNombre': 'Empanada', 'precioUnit': 6000},
            ],
          }),
          actualizando: actualizando,
          admiteAdicion: (_) => true,
          onCambiarEstado: onEstado ?? (_) {},
          onCancelar: onCancelar ?? () {},
          onAdicion: (_) {},
        );

    testWidgets('pedido pendiente: entregar con un toque; preparar y cancelar en "⋯"', (tester) async {
      final estados = <String>[];
      var cancelado = false;
      await _montar(tester, ronda('pendiente', onEstado: estados.add, onCancelar: () => cancelado = true), ancho: 320);
      expect(find.text('2 × Empanada'), findsOneWidget);
      expect(find.text('Agregar adición'), findsOneWidget);
      expect(find.text('Total'), findsNothing); // un solo plato: sería repetir el precio
      await tester.tap(find.text('Marcar entregado'));
      await tester.tap(find.byIcon(Icons.more_horiz));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Marcar en preparación'));
      await tester.pumpAndSettle();
      expect(estados, ['entregado', 'en_proceso']);
      await tester.tap(find.byIcon(Icons.more_horiz));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar pedido'));
      await tester.pumpAndSettle();
      expect(cancelado, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('pedido entregado: solo admite adiciones; cancelado, nada', (tester) async {
      await _montar(tester, ronda('entregado'));
      expect(find.text('Marcar entregado'), findsNothing);
      expect(find.byIcon(Icons.more_horiz), findsNothing);
      expect(find.text('Agregar adición'), findsOneWidget);
      await _montar(tester, ronda('cancelado'));
      expect(find.text('Agregar adición'), findsNothing);
    });

    testWidgets('la cabecera dice cuánto va y qué falta; con platos entregados no se cancela', (tester) async {
      var cancelada = false;
      final cuenta = _cuenta(saldo: 8000, rondas: [
        {'codigo': 'R1', 'estado': 'entregado', 'total': 30000},
      ]);
      await _montar(
        tester,
        CabeceraMesa(
          mesaNombre: 'Mesa del segundo piso junto a la ventana',
          cuentas: [cuenta, CuentaMesa.fromJson({'codigo': 'ORD2', 'referencia': 'Juan'})],
          activa: cuenta,
          onVolver: () {},
          onElegirCuenta: (_) {},
          onSeparar: () {},
          onCorregir: () {},
          onCancelar: () => cancelada = true,
        ),
        ancho: 320,
      );
      expect(find.text(r'$30.000'), findsOneWidget);
      expect(find.text(r'Pagado $22.000 · falta $8.000', findRichText: true), findsOneWidget);
      expect(find.text('Principal'), findsOneWidget);
      expect(find.text('Juan'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.more_horiz));
      await tester.pumpAndSettle();
      expect(find.text('Ya se entregaron platos'), findsOneWidget);
      await tester.tap(find.text('Cancelar cuenta'), warnIfMissed: false);
      expect(cancelada, isFalse);
      expect(tester.takeException(), isNull);
    });

    Future<void> pie(WidgetTester tester, CuentaMesa? cuenta) => _montar(
          tester,
          PieCuenta(menu: 'm', cuenta: cuenta, cerrando: false, onDelMenu: () {}, onFueraDelMenu: () {}, onPago: () {}, onCerrar: () {}),
          ancho: 320,
        );

    testWidgets('el pie ofrece lo que sigue: tomar pedido, pagar y por último cerrar', (tester) async {
      Map<String, dynamic> r(String e) => {'codigo': 'R1', 'estado': e, 'total': 30000};
      await pie(tester, null);
      expect(find.text('Tomar pedido'), findsOneWidget);
      await pie(tester, _cuenta(saldo: 8000, rondas: [r('listo')]));
      expect(find.text('Registrar pago'), findsNothing); // falta entregar
      await pie(tester, _cuenta(saldo: 8000, rondas: [r('entregado')]));
      expect(find.text('Registrar pago'), findsOneWidget);
      expect(find.text('Cerrar cuenta'), findsNothing);
      await pie(tester, _cuenta(saldo: -500, rondas: [r('entregado')]));
      expect(find.text('Registrar devolución'), findsOneWidget);
      await pie(tester, _cuenta(rondas: [r('entregado')]));
      expect(find.text('Cerrar cuenta'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('fuera del menú: pide qué es y el precio (0 si no se cobra)', (tester) async {
      final enviados = <Map<String, dynamic>>[];
      await _montar(tester, FueraDelMenuSheet(mesaNombre: 'Mesa 1', onAgregar: (_, items) async => enviados.addAll(items)), ancho: 320);
      await tester.tap(find.text('Agregar a la cuenta'));
      await tester.pump();
      expect(find.text('Escribe qué es.'), findsOneWidget);
      expect(find.text('Escribe el precio, o 0 si no se cobra.'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(0), 'Vela de cumpleaños');
      await tester.enterText(find.byType(TextFormField).at(1), '0');
      await tester.tap(find.byTooltip('Agregar uno'));
      await tester.tap(find.text('Agregar a la cuenta'));
      await tester.pump();
      expect(enviados.single, {
        'quantity': 2,
        'fueraDelMenu': {'nombre': 'Vela de cumpleaños', 'precio': 0},
      });
      expect(tester.takeException(), isNull);
    });

    testWidgets('el cupo no baja de las personas que ya entraron', (tester) async {
      await _montar(
        tester,
        CupoSheet(
          mesa: const Mesa(codigo: 'M', nombre: 'Mesa 1', qrActivo: QrActivo(personas: 3, cupo: 3)),
          onGuardar: (_) async {},
        ),
      );
      await tester.tap(find.byTooltip('Quitar uno'), warnIfMissed: false);
      await tester.pump();
      expect(find.text('3'), findsOneWidget);
      await tester.tap(find.byTooltip('Agregar uno'));
      await tester.pump();
      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('el QR bloqueado se activa desde la mesa', (tester) async {
      Mesa? activada;
      await _montar(
        tester,
        QrMesa(
          menu: 'MEN1',
          mesa: const Mesa(codigo: 'M', nombre: 'Mesa 1'),
          acciones: AccionesQr(ocupada: null, onActivar: (m) => activada = m, onBloquear: (_) {}, onCupo: (_) {}),
        ),
        ancho: 320,
      );
      expect(find.text('QR bloqueado'), findsOneWidget);
      await tester.tap(find.text('Activar QR'));
      expect(activada?.codigo, 'M');
      expect(tester.takeException(), isNull);
    });

    testWidgets('la orden conserva su id al reintentar y se vacía al enviarse', (tester) async {
      final o = Orden()..agregar(_item('Bandeja', 25000));
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 900);
      addTearDown(tester.view.reset);
      final enviados = <PedidoNuevo>[];
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: HojaOrden(
            orden: o,
            theme: const MenuTheme(primary: Color(0xFF4F46E5)),
            titulo: 'La orden',
            mesaNombre: 'Mesa 3',
            nota: (etiqueta: 'Nota', ejemplo: 'Ej', ayuda: 'Abre una cuenta nueva en Mesa 3.'),
            textoEnviar: 'Confirmar orden',
            exito: (titulo: '¡Orden enviada!', texto: 'Se agregó.', otra: 'Volver a la mesa'),
            onEnviar: (p) async {
              enviados.add(p);
              if (enviados.length == 1) throw Exception('sin señal');
            },
          ),
        ),
      ));
      expect(find.text('Bandeja'), findsOneWidget);
      expect(find.text('Abre una cuenta nueva en Mesa 3.'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'sin sal');
      await tester.tap(find.text('Confirmar orden'));
      await tester.pumpAndSettle();
      expect(o.items, hasLength(1)); // falló: la orden sigue ahí
      await tester.tap(find.text('Confirmar orden'));
      await tester.pumpAndSettle();
      expect(enviados[1].requestId, enviados[0].requestId);
      expect(enviados[1].nota, 'sin sal');
      expect(find.text('¡Orden enviada!'), findsOneWidget);
      expect(o.items, isEmpty);
      expect(tester.takeException(), isNull);
    });
  });
}

class _Avisos extends NotificacionContext {
  AvisoRecibido? _aviso;

  void llega(String tipo, String menu) {
    _aviso = (tipo: tipo, menu: menu, entidad: 'Mesa 1', recibido: DateTime.now());
    notifyListeners();
  }

  @override
  AvisoRecibido? get ultimoAviso => _aviso;
}
