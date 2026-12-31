import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zammpy_app/context/auth_context.dart';
import 'package:zammpy_app/modules/auth/hooks/use_register_form.dart';
import 'package:zammpy_app/modules/menu/editor/live/editor_models.dart';
import 'package:zammpy_app/modules/menu/editor/live/tabs/grupo_sheet.dart';
import 'package:zammpy_app/services/borradores.dart';
import 'package:zammpy_app/shared/borrador.dart';

class _Formulario extends StatefulWidget {
  const _Formulario({this.nombre = 'Pizza'});
  final String nombre;

  @override
  State<_Formulario> createState() => _FormularioState();
}

class _FormularioState extends State<_Formulario> with ConBorrador {
  late final _nombre = TextEditingController(text: widget.nombre);
  final _nota = TextEditingController();
  bool _activo = false;

  @override
  String get claveBorrador => 'prueba';
  @override
  Map<String, TextEditingController> get textosBorrador => {'nombre': _nombre, 'nota': _nota};
  @override
  Map<String, dynamic> otrosBorrador() => {'activo': _activo};
  @override
  void aplicarBorrador(Map<String, dynamic> datos) => _activo = datos['activo'] as bool? ?? _activo;

  @override
  void dispose() {
    _nombre.dispose();
    _nota.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      TextField(key: const Key('nombre'), controller: _nombre),
      TextField(key: const Key('nota'), controller: _nota),
      Switch(value: _activo, onChanged: (v) => setState(() => _activo = v)),
      TextButton(onPressed: borradorGuardado, child: const Text('Todo guardado')),
      TextButton(onPressed: () => borradorGuardado(const ['nombre']), child: const Text('Nombre guardado')),
    ],
  );
}

Future<void> _abrir(WidgetTester tester, [Widget formulario = const _Formulario()]) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: formulario)));
  await tester.pumpAndSettle();
}

Future<void> _cerrar(WidgetTester tester) => tester.pumpWidget(const SizedBox());

String _texto(WidgetTester tester, String campo) =>
    tester.widget<TextField>(find.byKey(Key(campo))).controller!.text;

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  testWidgets('salir de la app y volver a abrir el formulario devuelve lo escrito', (tester) async {
    await _abrir(tester);
    await tester.enterText(find.byKey(const Key('nota')), 'sin cebolla');
    await tester.tap(find.byType(Switch));
    await tester.pump();
    // entra una llamada: se guarda en ese instante, sin esperar
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(await Borradores.leer('prueba'), {'nota': 'sin cebolla', 'activo': true});
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await _cerrar(tester);

    await _abrir(tester);
    expect(_texto(tester, 'nota'), 'sin cebolla');
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    expect(find.text('Recuperamos lo que habías escrito.'), findsOneWidget);

    await tester.tap(find.text('Descartar'));
    await tester.pumpAndSettle();
    expect(_texto(tester, 'nota'), '');
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    expect(await Borradores.leer('prueba'), isNull);
  });

  testWidgets('solo conserva lo que cambió: lo demás es lo del servidor', (tester) async {
    await _abrir(tester);
    await tester.enterText(find.byKey(const Key('nota')), 'x');
    await _cerrar(tester);
    await _abrir(tester, const _Formulario(nombre: 'Pizza grande'));
    expect(_texto(tester, 'nombre'), 'Pizza grande');
    expect(_texto(tester, 'nota'), 'x');
    await _cerrar(tester);
  });

  testWidgets('al guardar se borra, entero o solo la parte guardada', (tester) async {
    await _abrir(tester);
    await tester.enterText(find.byKey(const Key('nombre')), 'Pasta');
    await tester.enterText(find.byKey(const Key('nota')), 'x');
    await tester.tap(find.text('Nombre guardado'));
    await tester.pumpAndSettle();
    expect(await Borradores.leer('prueba'), {'nota': 'x'});
    await tester.tap(find.text('Todo guardado'));
    await tester.pumpAndSettle();
    expect(await Borradores.leer('prueba'), isNull);
    await _cerrar(tester);
    await _abrir(tester);
    expect(find.text('Recuperamos lo que habías escrito.'), findsNothing);
  });

  testWidgets('un borrador de más de un día no vuelve', (tester) async {
    FlutterSecureStorage.setMockInitialValues({
      'borrador:prueba': jsonEncode({
        'en': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
        'datos': {'nota': 'viejo'},
      }),
    });
    await _abrir(tester);
    expect(_texto(tester, 'nota'), '');
  });

  testWidgets('cerrar sesión borra los borradores', (tester) async {
    await Borradores.guardar('a', {'x': 1});
    await AuthContext().forceLogout();
    expect(await Borradores.leer('a'), isNull);
  });

  testWidgets('el registro conserva los datos pero nunca la contraseña', (tester) async {
    final form = UseRegisterForm();
    await tester.pump();
    form.nombreCtrl.text = 'Ana';
    form.emailCtrl.text = 'ana@prueba.co';
    form.passwordCtrl.text = 'secreta123';
    form.setTelefono('+57 3001234567');
    form.dispose();
    await tester.pump();
    final guardado = jsonEncode(await Borradores.leer('registro'));
    expect(guardado, contains('Ana'));
    expect(guardado, contains('3001234567'));
    expect(guardado, isNot(contains('secreta123')));
  });

  testWidgets('grupo: vuelven sus opciones y quitar una quita la correcta', (tester) async {
    Widget hoja() => GrupoSheet(menuCodigo: 'm', orden: 0, grupo: LiveGroup(codigo: 'g', name: 'Sabores'));
    await _abrir(tester, hoja());
    for (final sabor in ['Coco', 'Mora']) {
      await tester.ensureVisible(find.text('Agregar opción'));
      await tester.tap(find.text('Agregar opción'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Opción').last, sabor);
    }
    await _cerrar(tester);
    await _abrir(tester, hoja());
    expect(find.text('Coco'), findsOneWidget);
    expect(find.text('Mora'), findsOneWidget);
    await tester.ensureVisible(find.byTooltip('Quitar opción').first);
    await tester.tap(find.byTooltip('Quitar opción').first, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Coco'), findsNothing);
    expect(find.text('Mora'), findsOneWidget);
    await _cerrar(tester);
  });
}
