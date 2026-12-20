import 'dart:math';

import 'api_client.dart';

// Equivalente a src/services/logroService.js. Los logros son de cada menú: su progreso (visitas, "me encanta",
// reseñas e invitaciones de ese menú) y sus días, que solo se aplican a ese mismo menú. Todo por código público.

class LogroService {
  LogroService._();

  // GET /api/v1/menus/:codigo/logros — logros con el progreso del menú (dueño o editor)
  static Future<List<Map<String, dynamic>>> delMenu(String menuCodigo) async =>
      _lista(await ApiClient.instance.get('/api/v1/menus/$menuCodigo/logros'));

  /// POST /api/v1/menus/:codigo/logros/aplicar — aplica al menú los días de los logros elegidos (solo el dueño).
  /// [requestId] hace la operación idempotente: reintentar con el mismo id no duplica días.
  /// Devuelve { diasAplicados, menuCodigo, idempotente }.
  static Future<Map<String, dynamic>> aplicar(
    String menuCodigo,
    List<String> logros,
    String requestId,
  ) async {
    final data = await ApiClient.instance.post(
      '/api/v1/menus/$menuCodigo/logros/aplicar',
      body: {'logros': logros, 'requestId': requestId},
    );
    return data is Map ? Map<String, dynamic>.from(data) : {};
  }

  /// Igual que newRequestId('achievement') de React; el backend acepta [A-Za-z0-9:_-]{8,64}.
  static String nuevoRequestId() {
    final r = Random.secure();
    final hex = List.generate(32, (_) => '0123456789abcdef'[r.nextInt(16)]).join();
    return 'achievement:$hex';
  }

  static List<Map<String, dynamic>> _lista(dynamic data) => data is List
      ? data.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
      : [];
}
