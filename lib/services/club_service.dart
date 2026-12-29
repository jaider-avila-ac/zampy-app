import 'api_client.dart';

Map<String, dynamic> _map(dynamic d) => d is Map ? Map<String, dynamic>.from(d) : const {};
List<Map<String, dynamic>> _lista(dynamic d) => d is List ? d.map(_map).toList() : const [];

/// El club de puntos de un menú (equivale a clubService.js).
class ClubService {
  ClubService._();

  static final _api = ApiClient.instance;

  // ── El cliente: { activo, pesosPorPunto, mesesVigencia, compraMinima, premios, puedeUnirse, socio | null }
  static Future<Map<String, dynamic>> ver(String menu) async => _map(await _api.get('/api/v1/public/club/$menu'));

  /// También cambia si acepta promociones.
  static Future<Map<String, dynamic>> unirse(String menu, {required bool aceptaPromos}) async =>
      _map(await _api.put('/api/v1/club/$menu/socio', body: {'aceptaPromos': aceptaPromos}));

  static Future<void> salir(String menu) => _api.delete('/api/v1/club/$menu/socio');

  // ── El QR de puntos del mesero
  static Future<Map<String, dynamic>> puntosDeCuenta(String cuenta) async => _map(await _api.get('/api/v1/public/puntos/$cuenta'));

  static Future<Map<String, dynamic>> sumarPuntos(String cuenta) async => _map(await _api.put('/api/v1/puntos/$cuenta'));

  // ── El dueño y los editores: cada cambio devuelve la configuración completa
  static String _club(String menu) => '/api/v1/menus/$menu/club';

  static Future<Map<String, dynamic>> configuracion(String menu) async => _map(await _api.get(_club(menu)));

  static Future<Map<String, dynamic>> guardar(String menu, Map<String, dynamic> datos) async =>
      _map(await _api.put(_club(menu), body: datos));

  /// [premio] null: uno nuevo.
  static Future<Map<String, dynamic>> guardarPremio(String menu, String? premio, Map<String, dynamic> datos) async => _map(premio == null
      ? await _api.post('${_club(menu)}/premios', body: datos)
      : await _api.put('${_club(menu)}/premios/$premio', body: datos));

  static Future<Map<String, dynamic>> eliminarPremio(String menu, String premio) async =>
      _map(await _api.delete('${_club(menu)}/premios/$premio'));

  static Future<List<Map<String, dynamic>>> clientes(String menu) async => _lista(await _api.get('${_club(menu)}/clientes'));

  static Future<List<Map<String, dynamic>>> compras(String menu, String cliente) async =>
      _lista(await _api.get('${_club(menu)}/clientes/$cliente/compras'));

  static Future<void> anularPuntos(String menu, String cliente, String compra) =>
      _api.post('${_club(menu)}/clientes/$cliente/compras/$compra/anular');
}
