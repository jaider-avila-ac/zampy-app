import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:zammpy_app/modules/menu/editor/mesas/dibujar_cartel.dart';
import 'package:zammpy_app/modules/menu/editor/mesas/imprimir_qr.dart';
import 'package:zammpy_app/modules/menu/editor/mesas/mesa_card.dart';
import 'package:zammpy_app/modules/menu/editor/mesas/qr_mesa_sheet.dart';
import 'package:zammpy_app/modules/orders/models/mesa.dart';

// Mesas y QR: el modelo, la tarjeta de quien administra y el cartel que se imprime.

Future<void> _montar(WidgetTester tester, Widget child, {double ancho = 360}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(ancho, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: child))));
}

void main() {
  test('mesa: QR activo, cuentas abiertas y quién la atiende', () {
    final m = Mesa.fromJson({
      'codigo': 'MES1',
      'nombre': 'Terraza',
      'capacidad': 4,
      'activo': true,
      'pedidosActivos': 3,
      'pedidosListos': 1,
      'abiertaPorOtro': true,
      'abiertaPorMeseroNombre': 'Ana',
      'cuentasAbiertas': [{}, {}],
      'qr': 'abc',
      'qrActivo': {'personas': 2, 'cupo': 4},
    });
    expect(m.ocupada, isTrue);
    expect(m.cuentasAbiertas, 2);
    expect(m.atendidaPor, 'Ana');
    expect(m.qrActivo!.cupo, 4);
    // al mesero no le llega el código impreso
    expect(Mesa.fromJson({'codigo': 'MES1', 'nombre': 'Terraza'}).qr, isNull);
  });

  test('las mesas van en orden natural', () {
    final nombres = ['Mesa 10', 'Barra', 'mesa 2', 'Mesa 1']..sort(compararNombres);
    expect(nombres, ['Barra', 'Mesa 1', 'mesa 2', 'Mesa 10']);
  });

  group('tarjeta', () {
    MesaCard tarjeta(Mesa mesa, {VoidCallback? onEliminar, VoidCallback? onAlternar}) => MesaCard(
          mesa: mesa,
          onVerQr: () {},
          onEditar: () {},
          onAlternar: onAlternar ?? () {},
          onCambiarQr: () {},
          onEliminar: onEliminar ?? () {},
        );

    testWidgets('con una cuenta abierta no se elimina ni se deja de usar, y dice por qué', (tester) async {
      var tocada = false;
      await _montar(
        tester,
        tarjeta(
          const Mesa(codigo: 'M', nombre: 'Terraza VIP', cuentasAbiertas: 1, qrActivo: QrActivo(personas: 2, cupo: 6)),
          onEliminar: () => tocada = true,
          onAlternar: () => tocada = true,
        ),
        ancho: 320,
      );
      expect(find.text('QR activo · 2 de 6 personas · cuenta abierta'), findsOneWidget);
      await tester.tap(find.byTooltip('Más opciones de Terraza VIP'));
      await tester.pumpAndSettle();
      expect(find.text('Tiene una cuenta abierta'), findsNWidgets(2));
      await tester.tap(find.text('Eliminar'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(tocada, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('fuera de uso se puede volver a usar', (tester) async {
      var alternada = false;
      await _montar(tester, tarjeta(const Mesa(codigo: 'M', nombre: 'Mesa 1', activo: false), onAlternar: () => alternada = true));
      expect(find.text('Fuera de uso'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.more_horiz));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Volver a usar'));
      await tester.pumpAndSettle();
      expect(alternada, isTrue);
    });
  });

  for (final ancho in [320.0, 800.0]) {
    testWidgets('ver el QR de una mesa ($ancho)', (tester) async {
      await _montar(
        tester,
        const QrMesaSheet(mesa: Mesa(codigo: 'M', nombre: 'Mesa 1', qr: 'abc'), negocio: 'Restaurante con un nombre larguísimo'),
        ancho: ancho,
      );
      expect(find.text('Compartir solo el QR'), findsOneWidget);
      expect(find.text('Compartir el cartel'), findsOneWidget);
      expect(find.text('Copiar enlace para NFC'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('el cartel se dibuja a su tamaño, con el QR en negro sobre blanco', (tester) async {
    await tester.runAsync(() async {
      final png = await aPng(tamanoCartel,
          (c) => dibujarCartel(c, negocio: 'Asadero', mesa: 'Mesa 1', enlace: 'https://app.zammpy.com/mesa/abc'));
      final imagen = (await (await ui.instantiateImageCodec(png)).getNextFrame()).image;
      expect((imagen.width, imagen.height), (1000, 1400));
      final px = (await imagen.toByteData())!;
      int rojo(int x, int y) => px.getUint8((y * 1000 + x) * 4);
      expect(rojo(125, 380), 255); // borde blanco del QR
      final colores = {for (var y = 400; y < 1100; y += 3) for (var x = 160; x < 840; x += 3) rojo(x, y)};
      expect(colores, {0, 255}); // sin grises: los cuadros quedan nítidos
    });
  });

  test('impresión: cuatro carteles por hoja, en carta y en A4', () async {
    final carteles = [for (var i = 0; i < 9; i++) pw.MemoryImage(_punto)];
    for (final hoja in [PdfPageFormat.letter, PdfPageFormat.a4]) {
      final doc = hojasDeCarteles(carteles, hoja);
      expect(doc.document.pdfPageList.pages, hasLength(3));
      expect(await doc.save(), isNotEmpty);
    }
  });
}

/// Un PNG de 1×1.
final _punto = Uri.parse('data:image/png;base64,'
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==')
    .data!
    .contentAsBytes();
