import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zammpy_app/modules/menu/editor/live/editor_models.dart';
import 'package:zammpy_app/modules/menu/public/edicion/producto/form_grupos.dart';
import 'package:zammpy_app/modules/menu/public/models/public_menu_model.dart';

final _grupos = [
  LiveGroup(codigo: 'G1', name: 'Sabores', seleccionModo: 'segun_cantidad'),
  LiveGroup(codigo: 'G2', name: 'Salsas'),
];

Future<Map<String, Object>> _abrir(WidgetTester tester, {List<ProductSize> cantidades = const []}) async {
  tester.view.physicalSize = const Size(360, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final guardado = <String, Object>{};
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: FormGrupos(
          menuCodigo: 'M1',
          producto: MenuProduct(id: 'P1', name: 'Duo', price: 5000, categoryId: 'C1', cantidades: cantidades),
          onListo: () async {},
          cargarGrupos: (_) async => _grupos,
          guardarParte: (_, _, parte, cuerpo) async => guardado[parte] = cuerpo,
        ),
      ),
    ),
  ));
  await tester.pump();
  return guardado;
}

Finder _campo(String etiqueta) => find.widgetWithText(TextField, etiqueta);

void main() {
  testWidgets('al marcar el grupo aparecen sus opciones y todo se guarda junto', (tester) async {
    final guardado = await _abrir(tester);
    expect(_campo('Elige hasta'), findsNothing);
    await tester.tap(find.text('Sabores'));
    await tester.pump();
    expect(find.text('¿Cuántos puede elegir de Sabores?'), findsOneWidget);
    await tester.enterText(_campo('Elige hasta'), '2');

    await tester.tap(find.text('Guardar')); // sin nombre no se guarda
    await tester.pump();
    expect(find.text('Escribe el nombre de esta opción.'), findsOneWidget);
    expect(guardado, isEmpty);

    await tester.enterText(_campo('Nombre'), '2 bolas');
    await tester.pump();
    expect(find.text(r'El cliente ve "2 bolas" por $5.000 y elige hasta 2 en Sabores.'), findsOneWidget);
    await tester.tap(find.text('Guardar'));
    await tester.pump();
    expect(guardado['grupos'], ['G1']);
    expect(guardado['cantidades'], {
      'titulo': null,
      'items': [
        {'label': '2 bolas', 'price': 5000.0, 'cantidad': 2},
      ],
    });
  });

  testWidgets('un grupo de otro tipo no pide opciones ni toca las guardadas', (tester) async {
    final guardado = await _abrir(tester);
    await tester.tap(find.text('Salsas'));
    await tester.pump();
    expect(_campo('Elige hasta'), findsNothing);
    await tester.tap(find.text('Guardar'));
    await tester.pump();
    expect(guardado.keys, ['grupos']);
  });

  testWidgets('las opciones guardadas sin grupo se ven y se pueden quitar', (tester) async {
    final guardado = await _abrir(tester, cantidades: const [ProductSize(id: 'a', label: '6 alitas', price: 9000)]);
    expect(find.text('Opciones con precio'), findsOneWidget);
    await tester.tap(find.byTooltip('Quitar'));
    await tester.pump();
    expect(find.text('Opciones con precio'), findsNothing);
    await tester.tap(find.text('Guardar'));
    await tester.pump();
    expect(guardado['cantidades'], {'titulo': null, 'items': []});
  });
}
