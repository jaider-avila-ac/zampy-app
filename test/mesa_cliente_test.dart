import 'package:flutter/material.dart' hide MenuTheme;
import 'package:flutter_test/flutter_test.dart';
import 'package:zammpy_app/modules/menu/public/hooks/orden.dart';
import 'package:zammpy_app/modules/menu/public/models/public_menu_model.dart';
import 'package:zammpy_app/modules/mesa/components/barra_mesa.dart';
import 'package:zammpy_app/modules/mesa/components/entrada_mesa.dart';
import 'package:zammpy_app/modules/mesa/components/pedido_mesa_card.dart';
import 'package:zammpy_app/modules/mesa/components/totales_mesa.dart';
import 'package:zammpy_app/modules/mesa/models/mesa_cliente.dart';
import 'package:zammpy_app/services/clave_mesa.dart';
import 'package:zammpy_app/shared/enlaces.dart';

// El cliente en la mesa: entrar con el QR, pedir y ver la cuenta de todos.

Map<String, dynamic> _pedido(String codigo, num total, {bool mio = false, String? persona, String estado = 'pendiente', int segundos = 0}) => {
      'codigo': codigo,
      'estado': estado,
      'total': total,
      'mio': mio,
      'persona': persona,
      'segundosParaCancelar': segundos,
      'items': [
        {'codigo': 'I$codigo', 'prodCodigo': 'P', 'prodNombre': 'Hamburguesa con nombre bastante largo', 'cantidad': 2, 'precioUnit': total / 2},
      ],
    };

CuentaCliente _cuenta(List<Map<String, dynamic>> pedidos, {num total = 0, num pagado = 0}) =>
    CuentaCliente.fromJson({'mesa': 'Mesa 1', 'total': total, 'pagado': pagado, 'saldo': total - pagado, 'pedidos': pedidos});

Future<void> _montar(WidgetTester tester, Widget child, {double ancho = 360, bool suelto = true}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(ancho, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: suelto ? Scaffold(body: SingleChildScrollView(child: child)) : child));
}

EntradaMesa _entrada(EstadoMesa estado, {bool seCerro = false, String? usuario, Future<void> Function(String?)? onEntrar}) => EntradaMesa(
      qr: 'QR',
      mesa: MesaCliente(estado: estado, negocio: 'Restaurante', mesa: 'Mesa 1'),
      seCerro: seCerro,
      usuario: usuario,
      onEntrar: onEntrar ?? (_) async {},
    );

void main() {
  test('un QR de Zammpy lleva al menú, a la mesa o a los puntos', () {
    expect(rutaDeQr('https://app.zammpy.com/mi-menu'), '/menu/mi-menu');
    expect(rutaDeQr('https://zammpy.com/menu/mi-menu'), '/menu/mi-menu');
    expect(rutaDeQr('https://app.zammpy.com/mesa/Ab12'), '/mesa/Ab12');
    expect(rutaDeQr('https://app.zammpy.com/puntos/Cu34'), '/puntos/Cu34');
    expect(rutaDeQr('https://app.zammpy.com/login'), isNull);
    expect(rutaDeQr('https://app.zammpy.com/mesa'), isNull);
    expect(rutaDeQr('https://otro.com/mesa/Ab12'), isNull);
    expect(rutaDeQr('cualquier texto'), isNull);
  });

  test('la clave del celular se lee de la respuesta', () {
    final c = ClaveMesa.leer('zammpy_mesa=abc-123; Path=/; Max-Age=43200; Secure; HttpOnly; SameSite=Strict')!;
    expect(c.clave, 'abc-123');
    expect(c.dura, const Duration(hours: 12));
    expect(ClaveMesa.leer('otra=1; Path=/'), isNull);
    expect(ClaveMesa.leer(null), isNull);
  });

  test('la orden de la mesa sigue ahí al volver y se olvida al salir', () {
    final item = {'productId': 'A', 'productName': 'A', 'unitPrice': 1000, 'quantity': 1};
    Orden(clave: 'QR').agregar(item);
    expect(Orden(clave: 'QR').cantidad, 1);
    expect(Orden(clave: 'OTRO').cantidad, 0);
    Orden.olvidar('QR');
    expect(Orden(clave: 'QR').cantidad, 0);
  });

  test('la cuenta separa lo mío, lo corregido y lo que se ve', () {
    final c = _cuenta([
      _pedido('1', 10000, mio: true),
      _pedido('2', 20000, persona: 'Ana'),
      _pedido('3', 5000, persona: 'Ana', estado: 'cancelado'),
      _pedido('4', 7000, mio: true, estado: 'cancelado'),
    ], total: 28000);
    expect(c.mio, 10000);
    expect(c.correccion, -2000);
    expect(c.visibles.map((p) => p.ronda.codigo), ['4', '2', '1']);
    expect(c.visibles[1].admiteAdiciones, isFalse); // lo pidió otra persona
    expect(_cuenta([_pedido('1', 10000, mio: true)], total: 10000).mio, 0); // ya lo dice el total
    expect(PedidoMesa.fromJson(_pedido('5', 1)).admiteAdiciones, isTrue); // lo anotó el mesero
  });

  testWidgets('sin cuenta se entra con el nombre', (tester) async {
    String? nombre;
    await _montar(tester, _entrada(EstadoMesa.disponible, onEntrar: (n) async => nombre = n), suelto: false);
    await tester.tap(find.text('Ver el menú'));
    await tester.pump();
    expect(nombre, isNull);
    await tester.enterText(find.byType(TextField), '  Ana ');
    await tester.pump();
    await tester.tap(find.text('Ver el menú'));
    await tester.pumpAndSettle();
    expect(nombre, 'Ana');
  });

  testWidgets('cada situación de la mesa dice qué hacer', (tester) async {
    await _montar(tester, _entrada(EstadoMesa.disponible, usuario: 'Carla Prueba'), suelto: false);
    expect(find.text('Hola, Carla Prueba'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await _montar(tester, _entrada(EstadoMesa.bloqueada), suelto: false);
    expect(find.text('Solicitar acceso'), findsOneWidget);
    await _montar(tester, _entrada(EstadoMesa.bloqueada, seCerro: true), suelto: false);
    expect(find.text('La mesa ya se cerró'), findsOneWidget);
    expect(find.text('Solicitar acceso'), findsNothing);
    await _montar(tester, _entrada(EstadoMesa.completa), suelto: false);
    expect(find.text('La mesa ya está completa'), findsOneWidget);
    await _montar(tester, _entrada(EstadoMesa.retirado), suelto: false);
    expect(find.text('Ya no estás en esta mesa'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final ancho in [320.0, 360.0, 560.0]) {
    testWidgets('el pedido propio se ve paso a paso y se puede cancelar a tiempo (${ancho.toInt()})', (tester) async {
      var cancelado = false;
      await _montar(
        tester,
        PedidoMesaCard(
          pedido: PedidoMesa.fromJson(_pedido('1', 36000, mio: true, estado: 'en_proceso', segundos: 90)),
          admiteAdicion: (_) => true,
          cancelando: false,
          onAdicion: (_) {},
          onCancelar: () => cancelado = true,
        ),
        ancho: ancho,
      );
      expect(find.textContaining('Tú'), findsOneWidget);
      expect(find.text('Preparando'), findsOneWidget);
      expect(find.text('Agregar adición'), findsOneWidget);
      await tester.tap(find.textContaining('Cancelar 1:'));
      expect(cancelado, isTrue);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('los totales solo muestran lo que aporta', (tester) async {
    await _montar(tester, TotalesMesa(cuenta: _cuenta([_pedido('1', 10000, mio: true)], total: 10000)));
    expect(find.text('Total de la mesa'), findsOneWidget);
    expect(find.text('Lo que pediste tú'), findsNothing);
    await _montar(
        tester, TotalesMesa(cuenta: _cuenta([_pedido('1', 10000, mio: true), _pedido('2', 5000)], total: 15000, pagado: 5000)));
    expect(find.text('Lo que pediste tú'), findsOneWidget);
    expect(find.text('Falta por pagar'), findsOneWidget);
    expect(find.text(r'$10.000'), findsNWidgets(2));
  });

  testWidgets('la barra aparece cuando hay algo que ver o enviar', (tester) async {
    Widget barra(num? cuenta, int cantidad) => BarraMesa(
        theme: const MenuTheme(primary: Color(0xFF4F46E5)),
        totalCuenta: cuenta,
        cantidad: cantidad,
        totalPedido: 9000,
        onCuenta: () {},
        onPedido: () {});
    await _montar(tester, barra(null, 0));
    expect(find.byType(FilledButton), findsNothing);
    await _montar(tester, barra(125000, 12), ancho: 320);
    expect(find.text('La cuenta'), findsOneWidget);
    expect(find.text('Enviar pedido (12)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
