import 'dart:io';

import 'package:flutter/material.dart' hide MenuTheme;
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:zammpy_app/components/menu_page.dart';
import 'package:zammpy_app/components/ui/imagen_red.dart';
import 'package:zammpy_app/context/auth_context.dart';
import 'package:zammpy_app/context/likes_context.dart';
import 'package:zammpy_app/modules/explore/components/infinite_explorer.dart';
import 'package:zammpy_app/modules/explore/components/menu_card.dart';
import 'package:zammpy_app/modules/explore/models/explore_models.dart';
import 'package:zammpy_app/modules/menu/public/components/product_card.dart';
import 'package:zammpy_app/modules/menu/public/models/public_menu_model.dart';
import 'package:zammpy_app/services/imagenes_guardadas.dart';

// Que abrir muchos menús no llene el teléfono: fotos reducidas, solo las que se ven, y limpieza de sobrantes.

const _servidor = 'https://manzana.zammpy.com/api/v1/public/media';

void main() {
  test('las fotos se piden reducidas, en pocos tamaños', () {
    expect(tamanoDeFoto(100), 160);
    expect(tamanoDeFoto(510), 640);
    expect(tamanoDeFoto(640), 640);
    expect(tamanoDeFoto(9000), 1440);
    const foto = '$_servidor/v123/menus/1/productos/foto.webp';
    expect(urlReducida(foto, 320), '$foto?w=320');
  });

  test('una foto que no es nuestra o ya viene transformada queda igual', () {
    for (final url in ['https://lh3.googleusercontent.com/a/foto', '$_servidor/v123/foto.webp?w=160', 'cualquier cosa']) {
      expect(urlReducida(url, 640), url);
    }
  });

  test('borra las copias viejas del selector de fotos y nada más', () async {
    final temporal = await Directory.systemTemp.createTemp('zammpy_prueba');
    addTearDown(() => temporal.delete(recursive: true));
    Future<File> crear(String ruta, {bool vieja = true}) async {
      final f = File('${temporal.path}/$ruta');
      await f.create(recursive: true);
      await f.writeAsString('12345');
      await f.setLastModified(DateTime.now().subtract(Duration(days: vieja ? 3 : 0)));
      return f;
    }

    final viejas = [await crear('scaled_1.jpg'), await crear('uuid-1/foto.PNG'), await crear('cartel.pdf')];
    final quedan = [
      await crear('hoy.jpg', vieja: false),
      await crear('uuid-2/hoy.jpg', vieja: false),
      await crear('otro.db'),
      await crear('otra/foto.jpg'),
      await crear('otra/datos.bin'),
      await crear('guardadas/foto.webp'),
    ];
    await ImagenesGuardadas.borrarSobrantes(temporal, conservar: 'guardadas');
    for (final f in viejas) {
      expect(await f.exists(), isFalse, reason: f.path);
    }
    for (final f in quedan) {
      expect(await f.exists(), isTrue, reason: f.path);
    }
    expect(await ImagenesGuardadas.pesoDe(temporal), quedan.length * 5);
  });

  testWidgets('un menú de 300 productos solo crea los que se ven', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(535, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthContext()),
          ChangeNotifierProvider(create: (_) => LikesContext()),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: MenuPage(
              staffMode: true,
              onAgregar: (_) {},
              menuData: PublicMenuData(
                info: const MenuInfo(name: 'Negocio'),
                theme: const MenuTheme(primary: Color(0xFF4F46E5)),
                slug: 'negocio',
                publicado: true,
                categories: [for (var c = 0; c < 6; c++) MenuCategory(id: '$c', name: 'Categoría $c', icon: 'all')],
                products: [
                  for (var i = 0; i < 300; i++)
                    MenuProduct(id: '$i', name: 'Plato $i', categoryId: '${i ~/ 50}', price: 1000),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.byType(ProductCard).evaluate().length, inInclusiveRange(1, 24));
    for (var i = 0; i < 5; i++) {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -1500));
      await tester.pump();
    }
    expect(find.byType(ProductCard).evaluate().length, inInclusiveRange(1, 24)); // las que pasaron se sueltan
    expect(find.text('Plato 0'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el explorador suelta las tarjetas que ya pasaron', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              InfiniteExplorer(
                items: [
                  for (var i = 0; i < 500; i++)
                    TarjetaMenu.fromJson({'codigo': 'C$i', 'slug': 's$i', 'nombre': 'Menú $i'}),
                ],
                loading: false,
                hasMore: false,
                likedIds: const {},
                conSesion: false,
                onTap: (_) {},
                onToggleLike: (_) {},
                onRequireLogin: () {},
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.byType(MenuCard).evaluate().length, lessThan(40));
  });
}
