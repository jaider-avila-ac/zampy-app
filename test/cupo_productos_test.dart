import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:zammpy_app/context/auth_context.dart';
import 'package:zammpy_app/modules/menu/public/edicion/comun/guardar.dart';
import 'package:zammpy_app/modules/menu/public/edicion/producto/cupo_menu.dart';
import 'package:zammpy_app/modules/menu/public/edicion/producto/form_nuevo_producto.dart';
import 'package:zammpy_app/modules/menu/public/edicion/producto/form_producto_basico.dart';
import 'package:zammpy_app/modules/menu/public/edicion/producto/foto_producto.dart';
import 'package:zammpy_app/modules/menu/public/models/public_menu_model.dart';
import 'package:zammpy_app/modules/subscription/utils/cupo_plan.dart';
import 'package:zammpy_app/services/api_client.dart';
import 'package:zammpy_app/services/image_upload_service.dart';

PublicMenuData _menu({required int conFoto, int soloTexto = 0, Map<String, dynamic>? plan}) => PublicMenuData.fromRoot({
      'codigo': 'M1',
      'subscription': {'limiteProductos': 30, 'limiteProductosTotal': 50, ...?plan},
      'draft': {
        'categories': [
          {'codigo': 'f', 'id': 'f', 'name': 'Granizados', 'tipoContenido': 'con_imagenes'},
          {'codigo': 't', 'id': 't', 'name': 'Bebidas', 'tipoContenido': 'sin_imagenes'},
        ],
        'products': [
          // los ocultos también ocupan cupo
          for (var i = 0; i < conFoto; i++)
            {'codigo': 'f$i', 'id': 'f$i', 'name': 'F$i', 'price': 1, 'categoryId': 'f', 'isVisible': i > 0},
          for (var i = 0; i < soloTexto; i++) {'codigo': 't$i', 'id': 't$i', 'name': 'T$i', 'price': 1, 'categoryId': 't'},
        ],
      },
    }, incluirOcultos: true, preferirBorrador: true);

CupoMenu _cupo(PublicMenuData m, {VoidCallback? onVerPlan}) =>
    CupoMenu(
        menuCodigo: 'M1', categorias: m.categories, productos: m.products, limites: m.limites,
        onActivada: (_) async {}, onVerPlan: onVerPlan);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('las mismas reglas del servidor', () {
    final lleno = _cupo(_menu(conFoto: 30));
    expect(lleno.avisoProducto('f')?.titulo, 'Límite de productos con foto alcanzado');
    expect(lleno.avisoProducto('t'), isNull);
    expect(_cupo(_menu(conFoto: 29, soloTexto: 20)).avisoProducto('f'), isNull);
    expect(_cupo(_menu(conFoto: 30, soloTexto: 20)).avisoProducto('t')?.titulo, 'Límite de productos alcanzado');

    // mover no aumenta el total: solo importa el cupo de la categoría de destino
    final m = _menu(conFoto: 25, soloTexto: 25);
    expect(_cupo(m).avisoProducto('f', moviendo: m.products.last), isNull);
    final n = _menu(conFoto: 30, soloTexto: 5);
    final deTexto = n.products.firstWhere((p) => p.categoryId == 't');
    expect(_cupo(n).avisoProducto('f', moviendo: deTexto), isNotNull);

    // sin datos del plan no se inventa un límite
    expect(CupoMenu(menuCodigo: 'M1', categorias: n.categories, productos: n.products, limites: const LimitesPlan(), onActivada: (_) async {}).avisoProducto('f'), isNull);
  });

  Future<void> montar(WidgetTester tester, Widget form) =>
      tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: form))));
  bool activo(WidgetTester tester) => tester.widget<BotonGuardar>(find.byType(BotonGuardar)).onPressed != null;

  testWidgets('producto nuevo: avisa al abrir, y en una categoría de solo texto deja crear', (tester) async {
    final m = _menu(conFoto: 30);
    var planes = 0;
    await montar(tester, FormNuevoProducto(
        menuCodigo: 'M1', categorias: m.categories, cupo: _cupo(m, onVerPlan: () => planes++), onListo: () async {}));
    expect(find.text('Límite de productos con foto alcanzado'), findsOneWidget);
    await tester.tap(find.text('Ver mi plan'));
    expect(planes, 1);

    await tester.enterText(find.byType(TextField).at(0), 'Agua');
    await tester.enterText(find.byType(TextField).at(1), '3000');
    await tester.pump();
    expect(activo(tester), isFalse);

    await tester.tap(find.text('Granizados'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bebidas').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Límite de productos'), findsNothing);
    expect(activo(tester), isTrue);
  });

  testWidgets('editar: con el cupo lleno se puede guardar, pero no pasarlo a una categoría con foto', (tester) async {
    final m = _menu(conFoto: 30, soloTexto: 1);
    await montar(tester, FormProductoBasico(
        menuCodigo: 'M1', producto: m.products.firstWhere((p) => p.categoryId == 't'),
        categorias: m.categories, cupo: _cupo(m), onListo: () async {}));
    expect(activo(tester), isTrue);
    await tester.tap(find.text('Bebidas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Granizados').last);
    await tester.pumpAndSettle();
    expect(find.text('Límite de productos con foto alcanzado'), findsOneWidget);
    expect(find.text('Ver mi plan'), findsNothing); // no es el dueño
    expect(activo(tester), isFalse);
  });

  test('categorías: el extra solo sirve para las de solo texto', () {
    final limites = LimitesPlan.fromJson({'limiteCategorias': 10, 'limiteCategoriasTotal': 13});
    AvisoDeCupo? aviso(int conFotos, int total, bool foto) =>
        avisoCupoCategorias(limites, conFotos: conFotos, total: total, vaConFoto: foto);
    expect(aviso(9, 12, true), isNull);
    expect(aviso(10, 10, false), isNull);
    expect(aviso(10, 10, true)?.detalle,
        'Tienes 10 categorías con foto y tu plan permite 10. Puedes agregar 3 más de solo texto.');
    expect(aviso(10, 13, false)?.titulo, 'Límite de categorías alcanzado');
  });

  testWidgets('sin plan: muestra lo que lleva y el plan recomendado, y activar la prueba da el cupo nuevo', (tester) async {
    Map<String, dynamic> plan({required bool activada}) => {
          'limiteProductos': activada ? 120 : 30,
          'limiteProductosTotal': activada ? 120 : 50,
          'limiteCategorias': activada ? 30 : 10,
          'limiteCategoriasTotal': activada ? 30 : 13,
          'planRecomendado': 'Plan Basico',
          'prueba': {'disponible': !activada, 'activada': activada, 'dias': 15, 'limiteProductos': 120, 'limiteCategorias': 30},
        };
    final m = _menu(conFoto: 30, plan: plan(activada: false));
    var limites = m.limites;
    final pedidos = <String>[];

    await http.runWithClient(() async {
      await montar(
        tester,
        StatefulBuilder(
          builder: (context, setState) => FormNuevoProducto(
            menuCodigo: 'M1',
            categorias: m.categories,
            cupo: CupoMenu(
              menuCodigo: 'M1',
              categorias: m.categories,
              productos: m.products,
              limites: limites,
              onActivada: (nuevos) async => setState(() => limites = nuevos),
            ),
            onListo: () async {},
          ),
        ),
      );
      expect(find.textContaining('Llevas 30 de 50 productos y 2 de 13 categorías.', findRichText: true), findsOneWidget);
      expect(find.textContaining('Plan Basico', findRichText: true), findsOneWidget);
      expect(find.textContaining('llegas a 120 productos y 30 categorías; tus 15 días empiezan cuando publiques.'), findsOneWidget);
      await tester.enterText(find.byType(TextField).at(0), 'Agua');
      await tester.enterText(find.byType(TextField).at(1), '3000');
      await tester.pump();
      expect(activo(tester), isFalse);

      await tester.tap(find.text('Activar prueba gratis'));
      await tester.pumpAndSettle();
    }, () => MockClient((r) async {
      pedidos.add('${r.method} ${r.url.path}');
      return http.Response(jsonEncode({'codigo': 'M1', 'subscription': plan(activada: true)}), 200);
    }));

    expect(pedidos, ['POST /api/v1/menus/M1/activar-prueba']);
    expect(find.textContaining('Límite de productos'), findsNothing);
    expect(find.textContaining('30 de 120', findRichText: true), findsOneWidget);
    expect(find.text('Agua'), findsOneWidget); // no pierde lo escrito
    expect(activo(tester), isTrue);
    await tester.pump(const Duration(seconds: 5)); // el aviso se va solo
  });

  group('la foto subida, si el producto no se guarda', () {
    late Directory carpeta;
    late FotoElegida foto;
    setUp(() async {
      FlutterSecureStorage.setMockInitialValues({});
      await AuthContext().login({'token': 't', 'refreshToken': 'r', 'email': 'qa@prueba.co', 'nombre': 'QA'});
      carpeta = await Directory.systemTemp.createTemp('zammpy');
      foto = FotoElegida(archivo: await File('${carpeta.path}/f.png').writeAsBytes([0x89, 0x50, 0x4E, 0x47]));
    });
    tearDown(() => carpeta.delete(recursive: true));

    Future<List<String>> pedidos(ApiException? error) async {
      final hechos = <String>[];
      await http.runWithClient(() async {
        final guardado = foto.guardarCon('menus/M1/productos', (url) async {
          expect(url, 'https://img/1');
          if (error != null) throw error;
        });
        await (error == null ? guardado : expectLater(guardado, throwsA(error)));
      }, () => MockClient((r) async {
        hechos.add('${r.method} ${r.url.queryParameters['url'] ?? ''}'.trim());
        return http.Response('{"url":"https://img/1"}', 200);
      }));
      return hechos;
    }

    test('se borra si el servidor lo rechaza', () async {
      expect(await pedidos(const ApiException('no cabe', status: 409)), ['POST', 'DELETE https://img/1']);
    });
    test('se conserva si se guardó, o si no se sabe', () async {
      for (final e in [null, const ApiException('sin conexión'), const ApiException('falló', status: 500)]) {
        expect(await pedidos(e), ['POST']);
      }
    });

    test('galería: si una no sube, se borran las que ya subieron y no se guarda; las de antes quedan', () async {
      final hechos = <String>[];
      var subidas = 0;
      await http.runWithClient(
        () => expectLater(
          ImageUploadService.guardarCon(
            [(url: 'https://img/vieja', archivo: null), (url: null, archivo: foto.archivo), (url: null, archivo: foto.archivo)],
            'menus/M1/galeria',
            (_) async => fail('no debía guardar'),
          ),
          throwsA(isA<ApiException>()),
        ),
        () => MockClient((r) async {
          hechos.add('${r.method} ${r.url.queryParameters['url'] ?? ''}'.trim());
          return r.method == 'POST' && ++subidas == 2
              ? http.Response('{"message":"muy pesada"}', 400)
              : http.Response('{"url":"https://img/1"}', 200);
        }),
      );
      expect(hechos, ['POST', 'POST', 'DELETE https://img/1']);
    });
  });
}
