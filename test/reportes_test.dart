import 'package:flutter/material.dart' hide MenuTheme;
import 'package:flutter_test/flutter_test.dart';
import 'package:zammpy_app/modules/auth/components/casilla_terminos.dart';
import 'package:zammpy_app/modules/menu/public/components/resena_card.dart';
import 'package:zammpy_app/modules/menu/public/models/public_menu_model.dart';
import 'package:zammpy_app/modules/menu/public/models/review_model.dart';
import 'package:zammpy_app/modules/profile/components/mi_reporte_card.dart';
import 'package:zammpy_app/modules/profile/models/mi_reporte.dart';

// Reportar una reseña, bloquear a quien la escribió y aceptar los Términos al crear la cuenta.

Future<void> _montar(WidgetTester tester, Widget child, {double ancho = 320}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(ancho, 800);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: child))));
}

void main() {
  const tema = MenuTheme(primary: Color(0xFF4F46E5));
  final ajena = ReviewModel.fromJson({
    'codigo': 'Abc123def456', 'autorNombre': 'María Fernanda de los Ángeles Rodríguez', 'texto': 'Muy rico todo',
    'tiempoRelativo': '27 dic. 2026',
  });

  testWidgets('una reseña ajena se puede reportar y su autor bloquear', (tester) async {
    final hecho = <String>[];
    await _montar(tester, ResenaCard(review: ajena, theme: tema,
        onReportar: () => hecho.add('reportar'), onBloquear: () => hecho.add('bloquear')));
    expect(tester.takeException(), isNull);
    for (final (texto, _) in [('Reportar reseña', 0), ('Bloquear a esta persona', 1)]) {
      await tester.tap(find.byTooltip('Opciones de la reseña'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(texto));
      await tester.pumpAndSettle();
    }
    expect(hecho, ['reportar', 'bloquear']);
    expect(ajena.id, 'Abc123def456');
  });

  testWidgets('la propia no tiene acciones', (tester) async {
    await _montar(tester, ResenaCard(review: ajena, theme: tema));
    expect(find.byTooltip('Opciones de la reseña'), findsNothing);
  });

  testWidgets('la de alguien bloqueado no se lee y se puede desbloquear', (tester) async {
    var desbloqueada = false;
    final r = ReviewModel.fromJson({'codigo': 'Abc123def456', 'autorNombre': null, 'texto': null, 'bloqueada': true});
    await _montar(tester, ResenaCard(review: r, theme: tema, onReportar: () {}, onBloquear: () {},
        onDesbloquear: () => desbloqueada = true));
    expect(tester.takeException(), isNull);
    expect(find.byTooltip('Opciones de la reseña'), findsNothing);
    await tester.tap(find.text('Desbloquear'));
    expect(desbloqueada, isTrue);
  });

  testWidgets('quien reportó ve el resultado y lo que reportó', (tester) async {
    await _montar(tester, MiReporteCard(reporte: MiReporte.fromJson({
      'menu': 'Restaurante con un nombre bastante largo de verdad', 'resena': 'Algo ofensivo', 'motivo': 'Odio, acoso o violencia',
      'fecha': 'hace 2 h', 'estado': 'retirado', 'resultado': 'Retiramos el contenido',
    })));
    expect(tester.takeException(), isNull);
    expect(find.text('Retiramos el contenido'), findsOneWidget);
    expect(find.text('Algo ofensivo'), findsOneWidget);
  });

  testWidgets('los Términos caben en un teléfono pequeño', (tester) async {
    await _montar(tester, CasillaTerminos(marcada: false, onCambiar: (_) {}), ancho: 300);
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Términos y condiciones', findRichText: true), findsOneWidget);
  });
}
