import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zammpy_app/shared/location_cascade_input.dart';

// los tres campos deben medir lo mismo en cualquier teléfono, también con la letra del sistema agrandada
Future<List<Size>> _medidas(
  WidgetTester tester,
  double ancho,
  double letra,
  LocationCascadeValue valor,
) async {
  tester.view.physicalSize = Size(ancho, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
          size: Size(ancho, 900),
          textScaler: TextScaler.linear(letra),
        ),
        child: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(36),
            child: LocationCascadeInput(
              value: valor,
              onChange: (_) {},
              mostrarDireccion: false,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  return tester
      .widgetList(find.byType(InputDecorator))
      .map((w) => tester.getSize(find.byWidget(w)))
      .toList();
}

void main() {
  const casos = {
    'vacío': LocationCascadeValue(),
    'con país': LocationCascadeValue(paisCodigo: 'CO'),
    'con municipio largo': LocationCascadeValue(
      paisCodigo: 'CO',
      divisionCodigo: 'd',
      divisionTipo: 'departamento',
      municipioCodigo: 'm',
      municipio: 'San Andrés de Sotavento y sus corregimientos',
    ),
  };

  for (final MapEntry(key: nombre, value: valor) in casos.entries) {
    testWidgets('$nombre: los tres campos tienen la misma altura', (
      tester,
    ) async {
      for (final ancho in [320.0, 360.0, 412.0, 800.0]) {
        for (final letra in [0.85, 1.0, 1.3, 1.6, 2.0]) {
          final medidas = await _medidas(tester, ancho, letra, valor);
          expect(medidas, hasLength(3));
          for (final m in medidas) {
            expect(
              m.height,
              closeTo(medidas.first.height, 0.5),
              reason: 'ancho $ancho, letra $letra: $medidas',
            );
          }
        }
      }
    });
  }

  testWidgets('en teléfono van uno debajo del otro y en tablet al lado', (
    tester,
  ) async {
    final telefono = await _medidas(
      tester,
      360,
      1,
      const LocationCascadeValue(),
    );
    expect(telefono[1].width, telefono[0].width);
    final tablet = await _medidas(tester, 800, 1, const LocationCascadeValue());
    expect(tablet[1].width, lessThan(tablet[0].width / 2));
    expect(tablet[1].width, tablet[2].width);
  });
}
