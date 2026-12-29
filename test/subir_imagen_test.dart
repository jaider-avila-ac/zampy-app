import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:zammpy_app/context/auth_context.dart';
import 'package:zammpy_app/services/api_client.dart';
import 'package:zammpy_app/services/image_upload_service.dart';
import 'package:zammpy_app/services/profile_service.dart';
import 'package:zammpy_app/shared/avisos.dart';

const _png = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 0];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('subir una foto', () {
    late Directory carpeta;
    late File foto;

    setUp(() async {
      FlutterSecureStorage.setMockInitialValues({});
      await AuthContext().login({'token': 'vieja', 'refreshToken': 'r1', 'email': 'qa@prueba.co', 'nombre': 'QA'});
      carpeta = await Directory.systemTemp.createTemp('zammpy');
      // La cámara o la galería pueden dar un nombre que no coincide con el contenido: manda el contenido.
      foto = await File('${carpeta.path}/foto.jpg').writeAsBytes(_png);
    });
    tearDown(() => carpeta.delete(recursive: true));

    Future<T> conServidor<T>(http.Response Function(http.Request) responder, Future<T> Function() prueba) =>
        http.runWithClient(prueba, () => MockClient((r) async => responder(r)));

    test('va marcada como imagen, que es lo que exige el servidor', () async {
      late http.Request pedido;
      final url = await conServidor((r) {
        pedido = r;
        return http.Response('{"url":"https://img/1"}', 200);
      }, () => ImageUploadService.upload(foto, 'menus/abc/productos'));

      expect(url, 'https://img/1');
      expect(pedido.url.queryParameters['folder'], 'menus/abc/productos');
      expect(String.fromCharCodes(pedido.bodyBytes).toLowerCase(), contains('content-type: image/png'));
    });

    test('la del perfil también, junto con los datos', () async {
      late String cuerpo;
      await conServidor((r) {
        cuerpo = String.fromCharCodes(r.bodyBytes).toLowerCase();
        return http.Response('{}', 200);
      }, () => ProfileService.updateProfile(nombre: 'Ana', apellido: 'Ruiz', fotoFile: foto));

      expect(cuerpo, allOf(contains('content-type: image/png'), contains('name="foto"'), contains('ana')));
    });

    test('si la sesión venció, la renueva y vuelve a enviarla', () async {
      final url = await conServidor((r) {
        if (r.url.path.endsWith('/auth/refresh')) {
          return http.Response('{"token":"nueva","refreshToken":"r2","email":"qa@prueba.co","nombre":"QA"}', 200);
        }
        return r.headers['Authorization'] == 'Bearer nueva'
            ? http.Response('{"url":"https://img/2"}', 200)
            : http.Response('{}', 401);
      }, () => ImageUploadService.upload(foto, 'x'));
      expect(url, 'https://img/2');
    });

    test('muestra el motivo que da el servidor', () async {
      await expectLater(
        conServidor((_) => http.Response('{"message":"La imagen no puede superar 10 MB"}', 400),
            () => ImageUploadService.upload(foto, 'x')),
        throwsA(isA<ApiException>().having((e) => e.message, 'mensaje', 'La imagen no puede superar 10 MB')),
      );
    });
  });

  testWidgets('el aviso se ve por encima de un panel abierto, uno a la vez, y se va solo', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (ctx) => SizedBox.expand(
                child: Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    TextButton(onPressed: () => avisar(ctx, 'Primero'), child: const Text('uno')),
                    TextButton(onPressed: () => avisar(ctx, 'Falló', error: true), child: const Text('dos')),
                  ]),
                ),
              ),
            ),
            child: const Text('abrir'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('uno'));
    await tester.pump();
    await tester.tap(find.text('dos'));
    await tester.pump();

    expect(find.text('Primero'), findsNothing);
    expect(find.text('Falló').hitTestable(), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Falló'), findsNothing);
  });
}
