import 'package:flutter/material.dart' hide MenuTheme;
import 'package:flutter_test/flutter_test.dart';
import 'package:zammpy_app/modules/club/components/elegir_premio.dart';
import 'package:zammpy_app/modules/club/components/qr_puntos_sheet.dart';
import 'package:zammpy_app/modules/club/components/tarjeta_puntos.dart';
import 'package:zammpy_app/modules/club/models/club.dart';
import 'package:zammpy_app/modules/menu/editor/club/cliente_club.dart';
import 'package:zammpy_app/modules/menu/editor/club/clientes_club.dart';
import 'package:zammpy_app/modules/menu/editor/club/costo_premio.dart';
import 'package:zammpy_app/modules/menu/editor/club/premio_sheet.dart';
import 'package:zammpy_app/modules/menu/editor/club/premios_club.dart';
import 'package:zammpy_app/modules/menu/editor/club/reglas_club.dart';
import 'package:zammpy_app/modules/menu/editor/club/use_club_menu.dart';
import 'package:zammpy_app/modules/menu/public/hooks/orden.dart';
import 'package:zammpy_app/modules/menu/public/models/public_menu_model.dart';
import 'package:zammpy_app/modules/orders/models/cuenta_mesa.dart';
import 'package:zammpy_app/shared/contraste.dart';

// El club de puntos: la tarjeta y los premios del cliente, y lo que configura el dueño.

Club _club({int? puntos, int minima = 0}) => Club.fromJson({
      'activo': true,
      'pesosPorPunto': 1000,
      'mesesVigencia': 6,
      'compraMinima': minima,
      'puedeUnirse': true,
      'premios': [
        {'codigo': 'G', 'nombre': 'Gaseosa personal', 'puntos': 30, 'valor': 900},
        {'codigo': 'P', 'nombre': 'Postre de la casa con un nombre bastante largo', 'puntos': 300, 'valor': 9000},
      ],
      'socio': puntos == null
          ? null
          : {'nombre': 'María Fernanda de los Ángeles Rodríguez Santamaría', 'puntos': puntos, 'venceEn': '2027-06-27T12:00:00Z'},
    });

Future<void> _montar(WidgetTester tester, Widget child, {double ancho = 360}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(ancho, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: child))));
}

ClienteClub _cliente({int puntos = 48, int compras = 3, String? ultima, String? telefono, bool promos = false}) => ClienteClub.fromJson({
      'codigo': 'C',
      'nombre': 'Camila Rojas',
      'puntos': puntos,
      'compras': compras,
      'ultimaCompra': ultima,
      'aceptaPromos': promos,
      'telefono': telefono,
    });

void main() {
  test('los puntos de una compra y el siguiente premio', () {
    final c = _club(puntos: 48);
    expect(c.puntosDe(24999), 24);
    expect(c.puntosDe(999), 0);
    expect(c.siguiente!.codigo, 'P');
    expect(c.alcanzados.map((p) => p.codigo), ['G']);
    expect(_club(puntos: 300).siguiente, isNull);
    expect(_club().alcanzados, isEmpty);
  });

  test('un premio nunca va solo ni por debajo de la compra mínima', () {
    final c = _club(puntos: 48, minima: 20000);
    expect(premioPara(c, 'G', 0), isNull);
    expect(premioPara(c, 'G', 19999), isNull);
    expect(premioPara(c, 'G', 20000), 'G');
    expect(premioPara(c, null, 20000), isNull);
    expect(premioPara(null, 'G', 20000), isNull);
  });

  test('cambiar de premio es otro pedido', () {
    final o = Orden()..agregar({'productId': 'x', 'unitPrice': 1000, 'quantity': 1});
    final antes = o.paraEnviar();
    o.esOtroPedido();
    final despues = o.paraEnviar(premio: 'G');
    expect(antes.premio, isNull);
    expect(despues.premio, 'G');
    expect(despues.requestId, isNot(antes.requestId));
  });

  test('lo que cuesta un premio y los puntos sugeridos', () {
    expect(porcentaje(costoPremio(valor: 900, puntos: 30, pesosPorPunto: 1000)!.parte), '3 %');
    expect(porcentaje(0.0274), '2,7 %');
    expect(costoPremio(valor: 0, puntos: 30, pesosPorPunto: 1000), isNull);
    expect(puntosSugeridos(3000, 1000), 100);
    expect(puntosSugeridos(500, 1000), 17);
    expect(puntosSugeridos(3100, 1000), 110);
    expect(puntosSugeridos(0, 1000), isNull);
  });

  test('un cliente: cuándo vino, si dejó de venir y su mensaje', () {
    final hoy = DateTime.parse('2026-12-28T12:00:00Z');
    expect(_cliente(compras: 0).resumen(hoy), 'Aún no ha comprado');
    expect(_cliente(ultima: '2026-12-26T10:00:00Z').resumen(hoy), '3 compras · última hace 2 días');
    expect(_cliente(ultima: '2026-12-28T10:00:00Z', compras: 1).resumen(hoy), '1 compra · última hoy');
    expect(_cliente(ultima: '2026-11-20T10:00:00Z').seFue(hoy), isTrue);
    expect(_cliente(ultima: '2026-12-20T10:00:00Z').seFue(hoy), isFalse);
    expect(_cliente(compras: 0).seFue(hoy), isFalse);
    expect(_cliente().whatsapp('Mi negocio'), isNull);
    final u = _cliente(telefono: '+57 300 123 4567').whatsapp('Mi negocio')!;
    expect(u.path, '/573001234567');
    expect(u.queryParameters['text'], contains('Hola Camila, te escribimos de Mi negocio. Tienes 48 puntos'));
  });

  test('el texto se lee sobre colores claros y oscuros', () {
    expect(textoSobre(const Color(0xFF4F46E5)), Colors.white);
    expect(textoSobre(const Color(0xFFFFD600)), isNot(Colors.white));
  });

  for (final ancho in [280.0, 360.0, 800.0]) {
    testWidgets('la tarjeta aguanta nombres largos en $ancho', (tester) async {
      await _montar(
          tester,
          TarjetaPuntos(
              theme: const MenuTheme(primary: Color(0xFF4F46E5)),
              negocio: 'Restaurante y asadero La Gran Esquina del Sabor de la Abuela en Sincelejo',
              socio: _club(puntos: 1234567).socio),
          ancho: ancho);
      expect(tester.takeException(), isNull);
      expect(find.text('1.234.567'), findsOneWidget);
      final t = tester.getSize(find.byType(AspectRatio));
      expect(t.width, lessThanOrEqualTo(384));
      expect(t.width / t.height, closeTo(856 / 540, 0.01));
    });

    testWidgets('las secciones del dueño caben en $ancho', (tester) async {
      final ctrl = UseClubMenu('m')
        ..club = _club()
        ..clientes = [_cliente(ultima: '2026-12-26T10:00:00Z', telefono: '+573001234567', promos: true), _cliente(compras: 0)];
      addTearDown(ctrl.dispose);
      await _montar(
          tester,
          Column(children: [ReglasClub(ctrl: ctrl), PremiosClub(ctrl: ctrl), ClientesClub(ctrl: ctrl, negocio: 'Mi negocio')]),
          ancho: ancho);
      expect(tester.takeException(), isNull);
      expect(find.text('Escribirle'), findsOneWidget);
      expect(find.text('No aceptó mensajes'), findsOneWidget);
      expect(find.text('Ver compras'), findsOneWidget); // solo quien ha comprado
      expect(find.text('Guardar'), findsNothing); // sin cambios no hay qué guardar
    });
  }

  testWidgets('elegir y quitar un premio; por debajo de la mínima dice cuánto falta', (tester) async {
    String? elegido;
    Widget hoja(num total) => StatefulBuilder(
        builder: (_, set) => ElegirPremio(
            theme: const MenuTheme(primary: Color(0xFF4F46E5)),
            club: _club(puntos: 48, minima: 20000),
            total: total,
            elegido: elegido,
            onElegir: (p) => set(() => elegido = p)));
    await _montar(tester, hoja(15000));
    expect(find.textContaining(r'Agrega $5.000 más'), findsOneWidget);
    expect(find.text('Gaseosa personal'), findsNothing);
    await _montar(tester, hoja(25000));
    expect(find.textContaining('Postre'), findsNothing); // no le alcanza
    await tester.tap(find.text('Gaseosa personal'));
    await tester.pump();
    expect(elegido, 'G');
    expect(find.text('Agregado'), findsOneWidget);
    await tester.tap(find.text('Gaseosa personal'));
    await tester.pump();
    expect(elegido, isNull);
  });

  testWidgets('crear un premio con los puntos recomendados', (tester) async {
    (String, int, int)? guardado;
    await _montar(
        tester,
        PremioSheet(
          menu: 'm',
            pesosPorPunto: 1000,
            onGuardar: (codigo, {required nombre, required valor, required puntos}) async => guardado = (nombre, valor, puntos)));
    await tester.enterText(find.byType(TextField).at(0), 'Café');
    await tester.enterText(find.byType(TextField).at(1), '3000');
    await tester.pump();
    await tester.tap(find.text('Usar 100 puntos (recomendado)'));
    await tester.pump();
    expect(find.textContaining(r'después de comprar $100.000. Te cuesta el 3 %'), findsOneWidget);
    await tester.tap(find.text('Crear premio'));
    await tester.pump();
    expect(guardado, ('Café', 3000, 100));
  });

  testWidgets('el QR de puntos solo se ofrece si hay puntos por entregar', (tester) async {
    CuentaMesa cuenta(bool qr) => CuentaMesa.fromJson({'codigo': 'C', 'mesaNombre': 'Mesa 1', 'qrDePuntos': qr});
    await _montar(tester, BotonQrPuntos(menu: 'm', cuenta: cuenta(false)));
    expect(find.byType(OutlinedButton), findsNothing);
    await _montar(tester, BotonQrPuntos(menu: 'm', cuenta: cuenta(true)));
    expect(find.text('QR de puntos para el cliente'), findsOneWidget);
  });
}
