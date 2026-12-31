import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart' hide MenuTheme;
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:zammpy_app/components/menu_page.dart';
import 'package:zammpy_app/context/auth_context.dart';
import 'package:zammpy_app/context/likes_context.dart';
import 'package:zammpy_app/modules/menu/public/components/boton_encanta.dart';
import 'package:zammpy_app/modules/menu/public/models/public_menu_model.dart';

class _Sesion extends AuthContext {
  _Sesion(this.abierta);
  final bool abierta;
  @override
  bool get isLoggedIn => abierta;
  @override
  String? get email => abierta ? 'ana' : null;
}

Future<void> _con(
  WidgetTester tester, {
  bool sesion = false,
  bool esPropio = false,
  bool enMesa = false,
  bool abiertas = false,
  double ancho = 360,
  required Future<void> Function() prueba,
}) async {
  FlutterSecureStorage.setMockInitialValues({});
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(ancho, 780);
  addTearDown(tester.view.reset);
  var encanta = false;
  http.Response json(Object o) => http.Response.bytes(utf8.encode(jsonEncode(o)), 200);
  final red = MockClient((r) async {
    final ruta = r.url.path;
    if (ruta.endsWith('/resumen')) return json({'meEncantas': 12, 'totalResenas': 3});
    if (ruta.endsWith('/me-encanta') && r.method == 'POST') {
      encanta = !encanta;
      return json({'meEncanta': encanta, 'total': encanta ? 13 : 12});
    }
    if (ruta.endsWith('/resena') && r.method == 'POST') {
      return json({'codigo': 'r9', 'autorNombre': 'Ana', 'texto': 'Excelente', 'esPropia': true});
    }
    if (ruta.contains('/resenas')) {
      return json({
        'items': [
          {'codigo': 'r1', 'autorNombre': 'Luis', 'texto': 'Muy rico todo', 'esPropia': false},
        ],
        'siguiente': null,
      });
    }
    return json([]);
  });
  await http.runWithClient(() async {
    final auth = _Sesion(sesion);
    final likes = LikesContext();
    await likes.updateFromAuth(auth);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthContext>.value(value: auth),
          ChangeNotifierProvider.value(value: likes),
        ],
        child: MaterialApp.router(
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => Scaffold(
                  body: MenuPage(
                    menuSlug: 'casa',
                    menuCodigo: 'M1',
                    esPropio: esPropio,
                    resenasAbiertas: abiertas,
                    onAgregar: enMesa ? (_) {} : null,
                    menuData: PublicMenuData(
                      info: const MenuInfo(name: 'La Burguesía del Centro'),
                      theme: const MenuTheme(primary: Color(0xFF4F46E5)),
                      slug: 'casa',
                      publicado: true,
                      categories: const [MenuCategory(id: 'a', name: 'Platos', icon: 'all')],
                      products: [
                        for (var i = 0; i < 80; i++)
                          MenuProduct(id: '$i', name: 'Plato $i', categoryId: 'a', price: 1000),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await prueba();
    expect(tester.takeException(), isNull);
  }, () => red);
}

Finder _boton(String etiqueta) => find.bySemanticsLabel(etiqueta);

void main() {
  // con la letra de prueba (cuadros) nada cabe: se mide con la del teléfono
  setUpAll(() async {
    final letra = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf');
    await (FontLoader('Roboto')..addFont(letra.readAsBytes().then(ByteData.sublistView))).load();
  });

  for (final ancho in [320.0, 360.0, 900.0]) {
    testWidgets('me encanta en la portada y reseñas siempre arriba ($ancho)', (tester) async {
      await _con(
        tester,
        ancho: ancho,
        prueba: () async {
          expect(find.text('Me encanta 12').hitTestable(), findsOneWidget);
          await tester.drag(find.byType(CustomScrollView), const Offset(0, -2500));
          await tester.pumpAndSettle();
          expect(tester.getRect(_boton('Reseñas (3)')).bottom, lessThan(57));
        },
      );
    });
  }

  testWidgets('sin sesión el corazón pide entrar', (tester) async {
    await _con(
      tester,
      prueba: () async {
        await tester.tap(find.text('Me encanta 12'));
        await tester.pumpAndSettle();
        expect(find.text('Inicia sesión'), findsOneWidget);
      },
    );
  });

  testWidgets('con sesión el corazón suma y se puede dejar la reseña sin bajar', (tester) async {
    await _con(
      tester,
      sesion: true,
      prueba: () async {
        await tester.tap(find.text('Me encanta 12'));
        await tester.pumpAndSettle();
        expect(find.text('Me encanta 13'), findsOneWidget);

        await tester.tap(_boton('Reseñas (3)'));
        await tester.pumpAndSettle();
        expect(find.text('Muy rico todo'), findsOneWidget);
        await tester.enterText(find.byType(TextField), 'Excelente');
        await tester.pump();
        await tester.tap(find.text('Enviar'));
        await tester.pumpAndSettle();
        expect(find.text('¡Gracias por tu opinión!'), findsOneWidget);
        expect(find.text('Reseñas (4)'), findsOneWidget);
        expect(find.text('Ya dejaste una reseña en este menú'), findsOneWidget);
      },
    );
  });

  testWidgets('desde un pedido entregado llega con las reseñas abiertas', (tester) async {
    await _con(tester, abiertas: true, prueba: () async => expect(find.text('Muy rico todo'), findsOneWidget));
  });

  testWidgets('el dueño ve las reseñas pero no su corazón; en una mesa no va ninguno', (tester) async {
    await _con(
      tester,
      esPropio: true,
      prueba: () async {
        expect(find.byType(BotonEncanta), findsNothing);
        expect(_boton('Reseñas (3)'), findsOneWidget);
      },
    );
    await _con(
      tester,
      enMesa: true,
      abiertas: true,
      prueba: () async {
        expect(find.byType(BotonEncanta), findsNothing);
        expect(_boton('Reseñas (3)'), findsNothing);
      },
    );
  });
}
