import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:zammpy_app/context/auth_context.dart';
import 'package:zammpy_app/services/api_client.dart';

const _persona = {'token': 'vieja', 'refreshToken': 'r1', 'email': 'qa@prueba.co', 'nombre': 'QA'};

/// El servidor rechaza la clave vieja y responde [alRenovar] cuando la app intenta renovarla.
Future<T> _conServidor<T>(
  FutureOr<http.Response> Function() alRenovar,
  Future<T> Function(List<http.Request> pedidos) prueba,
) {
  final pedidos = <http.Request>[];
  return http.runWithClient(
    () => prueba(pedidos),
    () => MockClient((r) async {
      pedidos.add(r);
      if (r.url.path.endsWith('/auth/refresh')) return alRenovar();
      if (r.url.path.endsWith('/auth/logout')) return http.Response('', 204);
      return http.Response('{}', r.headers['Authorization'] == 'Bearer nueva' ? 200 : 401);
    }),
  );
}

http.Response _renovada() =>
    http.Response(jsonEncode({..._persona, 'token': 'nueva', 'refreshToken': 'r2'}), 200);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AuthContext auth;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    auth = AuthContext();
    await auth.login(_persona);
  });

  Future<String?> guardado() => const FlutterSecureStorage().read(key: 'auth');
  Future<void> pedir() => ApiClient.instance.get('/api/v1/user/me').catchError((_) => null);

  test('cerrar sesión la anula en el servidor y la borra del teléfono', () async {
    await _conServidor(_renovada, (pedidos) async {
      await auth.logout();
      expect(pedidos.single.url.path, '/api/v1/auth/logout');
      expect(pedidos.single.headers['Authorization'], 'Bearer vieja');
    });
    expect(auth.isLoggedIn, isFalse);
    expect(ApiClient.instance.token, isNull);
    expect(await guardado(), isNull);
  });

  test('si el servidor anuló la sesión, la app sale de la cuenta', () async {
    await _conServidor(() => http.Response('{"message":"TOKEN_EXPIRED"}', 401), (_) => pedir());
    expect(auth.isLoggedIn, isFalse);
    expect(await guardado(), isNull);
  });

  test('sin conexión al renovar, la sesión se conserva', () async {
    await _conServidor(() => throw http.ClientException('sin red'), (_) => pedir());
    expect(auth.isLoggedIn, isTrue);
  });

  test('salir mientras se renueva no vuelve a abrir la sesión y anula la clave nueva', () async {
    final espera = Completer<http.Response>();
    await _conServidor(() => espera.future, (pedidos) async {
      final peticion = pedir();
      await pumpEventQueue();
      await auth.logout();
      espera.complete(_renovada());
      await peticion;
      expect(pedidos.map((r) => r.headers['Authorization']), contains('Bearer nueva'));
    });
    expect(auth.isLoggedIn, isFalse);
    expect(await guardado(), isNull);
  });
}
