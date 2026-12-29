import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zammpy_app/context/notificacion_context.dart';
import 'package:zammpy_app/modules/cocina/components/pedido_cocina_card.dart';
import 'package:zammpy_app/modules/cocina/components/tablero_cocina.dart';
import 'package:zammpy_app/modules/cocina/models/pedido_cocina.dart';
import 'package:zammpy_app/modules/cocina/utils/columnas.dart';
import 'package:zammpy_app/modules/dashboard/models/dashboard_models.dart';
import 'package:zammpy_app/modules/menu/editor/atencion/barra_secciones.dart';
import 'package:zammpy_app/modules/menu/editor/atencion/seccion_atencion.dart';
import 'package:zammpy_app/modules/orders/components/boton_cancelar_pedido.dart';
import 'package:zammpy_app/modules/orders/hooks/eventos_pedidos.dart';

// Cocina: el tablero, lo que ve cada rol y cómo avanza un pedido.

Map<String, dynamic> _mesa({String codigo = 'RON1', String estado = 'pendiente', int minutos = 3}) => {
      'origen': 'mesa',
      'codigo': codigo,
      'estado': estado,
      'titulo': 'Mesa 4',
      'cuenta': 'Cumpleaños',
      'persona': 'Pedro',
      'nota': 'Todo para la misma hora',
      'creadoEn': DateTime.now().subtract(Duration(minutes: minutos)).toIso8601String(),
      'total': 57000,
      'items': [
        {
          'nombre': 'Hamburguesa',
          'cantidad': 2,
          'precioUnit': 22000,
          'opciones': [
            {'titulo': 'Tamaño', 'valor': 'Doble'},
            {'titulo': 'Sin', 'valor': 'Cebolla, Tomate'},
            {'titulo': 'Adiciones', 'valor': 'Tocineta'},
            {'titulo': 'Salsas', 'valor': 'BBQ, Ajo'},
          ],
          'nota': 'Término medio',
          'adicion': false,
        },
        {'nombre': 'Limonada', 'cantidad': 1, 'precioUnit': 13000, 'opciones': [], 'nota': null, 'adicion': true},
      ],
      'entrega': null,
    };

Map<String, dynamic> _domicilio({String codigo = 'PED1', String estado = 'listo', bool conEntrega = true}) => {
      'origen': 'domicilio',
      'codigo': codigo,
      'estado': estado,
      'titulo': 'Domicilio',
      'persona': 'Laura Gómez',
      'creadoEn': DateTime.now().subtract(const Duration(minutes: 95)).toIso8601String(),
      'total': 18000,
      'items': [
        {'nombre': 'Pizza personal', 'cantidad': 1, 'precioUnit': 18000, 'opciones': [], 'adicion': false},
      ],
      if (conEntrega)
        'entrega': {
          'telefono': '3001234567',
          'direccion': 'Calle 10 # 5-20',
          'referencia': 'Casa azul',
          'repartidorCodigo': 'USR1',
          'repartidorNombre': 'Carlos',
        },
    };

class _Registro {
  final movidos = <(String, String)>[];
  final abiertos = <String>[];
  final entregados = <String>[];

  AccionesTablero acciones({String? moviendo}) => AccionesTablero(
        moviendo: moviendo,
        onMover: (p, e) => movidos.add((p.codigo, e)),
        onAbrir: (p) => abiertos.add(p.codigo),
        onEntregar: (p) => entregados.add(p.codigo),
      );
}

Future<void> _montar(WidgetTester tester, Widget child, {required Size tamano}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = tamano;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
}

void main() {
  group('modelo', () {
    test('ronda de mesa: cuenta, nota, opciones y adición', () {
      final p = PedidoCocina.fromJson(_mesa());
      expect(p.esDomicilio, isFalse);
      expect(p.cuenta, 'Cumpleaños');
      expect(p.items.first.opciones.map((o) => o.titulo), ['Tamaño', 'Sin', 'Adiciones', 'Salsas']);
      expect(p.items.last.adicion, isTrue);
      expect(p.entrega, isNull);
    });

    test('a la cocina no le llegan los datos de entrega', () {
      expect(PedidoCocina.fromJson(_domicilio()).entrega?.direccion, 'Calle 10 # 5-20');
      expect(PedidoCocina.fromJson(_domicilio(conEntrega: false)).entrega, isNull);
    });

    test('espera: se marca demorado a los 20 minutos', () {
      final ahora = DateTime(2026, 12, 28, 12);
      String texto(int min) => espera(ahora.subtract(Duration(minutes: min)), ahora).texto;
      expect(texto(0), 'Ahora');
      expect(texto(19), '19 min');
      expect(texto(95), '1 h 35 min');
      expect(espera(ahora.subtract(const Duration(minutes: 19)), ahora).demorado, isFalse);
      expect(espera(ahora.subtract(const Duration(minutes: 20)), ahora).demorado, isTrue);
      // el reloj del equipo atrasado no da tiempos negativos
      expect(espera(ahora.add(const Duration(minutes: 5)), ahora).texto, 'Ahora');
    });

    test('el menú dice si su plan trae mesas; sin el dato no se bloquea nada', () {
      expect(MenuResumen.fromJson({'codigo': 'M', 'atiendeMesas': false}).atiendeMesas, isFalse);
      expect(MenuResumen.fromJson({'codigo': 'M'}).atiendeMesas, isTrue);
      expect(nombreAtencion(atiendeMesas: false), 'Cocina y pedidos');
    });
  });

  group('tablero', () {
    final pedidos = [
      PedidoCocina.fromJson(_mesa()),
      PedidoCocina.fromJson(_mesa(codigo: 'RON2', estado: 'en_proceso', minutos: 25)),
      PedidoCocina.fromJson(_domicilio()),
    ];

    testWidgets('celular: una columna por pestaña', (tester) async {
      final r = _Registro();
      await _montar(tester, TableroCocina(pedidos: pedidos, acciones: r.acciones()), tamano: const Size(360, 780));
      expect(find.text('Nuevos (1)'), findsOneWidget);
      expect(find.textContaining('2 × Hamburguesa', findRichText: true), findsOneWidget);
      expect(find.textContaining('SIN Cebolla, Tomate', findRichText: true), findsOneWidget);
      expect(find.text('Nota: Todo para la misma hora'), findsOneWidget);
      expect(find.textContaining('Adición para Limonada', findRichText: true), findsOneWidget);
      await tester.tap(find.text('Empezar'));
      expect(r.movidos, [('RON1', 'en_proceso')]);

      await tester.tap(find.text('Listos (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Empezar'), findsNothing);
      await tester.tap(find.text('Entrega'));
      await tester.tap(find.text('Entregado'));
      await tester.tap(find.text('Aún no está listo'));
      expect(r.abiertos, ['PED1']);
      expect(r.entregados, ['PED1']);
      expect(r.movidos.last, ('PED1', 'en_proceso'));
      expect(tester.takeException(), isNull);
    });

    for (final ancho in [700.0, 1280.0]) {
      testWidgets('tablet: las tres columnas a la vez ($ancho)', (tester) async {
        await _montar(tester, TableroCocina(pedidos: pedidos, acciones: _Registro().acciones()), tamano: Size(ancho, 800));
        for (final t in ['Nuevos', 'Preparando', 'Listos', 'Empezar', 'Listo', 'Entregado']) {
          expect(find.text(t), findsOneWidget, reason: t);
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('quien cocina no ve la entrega ni puede entregar', (tester) async {
      await _montar(
        tester,
        TableroCocina(
          pedidos: [PedidoCocina.fromJson(_domicilio(conEntrega: false))],
          acciones: _Registro().acciones(),
        ),
        tamano: const Size(1024, 768),
      );
      expect(find.text('Entrega'), findsNothing);
      expect(find.text('Entregado'), findsNothing);
      expect(find.text('Aún no está listo'), findsOneWidget);
    });

    testWidgets('mientras se guarda uno, ninguno se puede mover', (tester) async {
      final r = _Registro();
      await _montar(tester, TableroCocina(pedidos: pedidos, acciones: r.acciones(moviendo: 'RON2')), tamano: const Size(1024, 768));
      await tester.tap(find.text('Empezar'));
      expect(r.movidos, isEmpty);
    });

    testWidgets('al tocar el encabezado se contrae y se despliega', (tester) async {
      await _montar(tester, TableroCocina(pedidos: [pedidos.first], acciones: _Registro().acciones()), tamano: const Size(360, 780));
      await tester.tap(find.text('Mesa 4'));
      await tester.pumpAndSettle();
      expect(find.text('2 × Hamburguesa, 1 × Limonada'), findsOneWidget);
      expect(find.text('Total'), findsNothing);
    });
  });

  for (final ancho in [320.0, 360.0, 800.0]) {
    testWidgets('las cuatro secciones caben ($ancho)', (tester) async {
      SeccionAtencion? elegida;
      await _montar(
        tester,
        BarraSecciones(secciones: SeccionAtencion.values, activa: SeccionAtencion.cocina, onElegir: (s) => elegida = s),
        tamano: Size(ancho, 600),
      );
      await tester.tap(find.text('Mesas y QR'));
      expect(elegida, SeccionAtencion.mesas);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('cancelar: cuenta el tiempo que queda y desaparece al acabarse', (tester) async {
    var cancelado = false;
    Widget boton(DateTime hasta) => BotonCancelarPedido(hasta: hasta, cancelando: false, onPressed: () => cancelado = true);
    await _montar(tester, boton(DateTime.now().add(const Duration(seconds: 125))), tamano: const Size(360, 600));
    expect(find.textContaining('Cancelar 2:0'), findsOneWidget);
    await tester.tap(find.byType(OutlinedButton));
    expect(cancelado, isTrue);
    await _montar(tester, boton(DateTime.now()), tamano: const Size(360, 600));
    expect(find.byType(OutlinedButton), findsNothing);
  });

  test('avisos en vivo: los que llegan mientras se consulta se juntan en una sola consulta', () async {
    final avisos = _Avisos();
    var consultas = 0;
    final eventos = EventosPedidos(avisos, 'MEN1', () async {
      consultas++;
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    avisos
      ..llega('MEN1')
      ..llega('MEN1')
      ..llega('MEN1')
      ..llega('OTRO');
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(consultas, 2); // la primera y una más con lo último
    eventos.cerrar();
    avisos.llega('MEN1');
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(consultas, 2);
  });
}

class _Avisos extends NotificacionContext {
  int _seq = 0;
  String? _menu;

  void llega(String menu) {
    _seq++;
    _menu = menu;
    notifyListeners();
  }

  @override
  int get pedidosSeq => _seq;
  @override
  String? get pedidosMenuCodigo => _menu;
}
