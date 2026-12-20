import 'api_client.dart';

// Equivalente a src/services/invitacionService.js. Las invitaciones son de cada menú: el enlace
// (/invite/{código}) es del menú y cada invitación completada suma a los logros de ese menú.

class InvitacionService {
  InvitacionService._();

  // GET /api/v1/menus/:codigo/invitaciones
  // { codigoInv, invActivo, pendientes, completadas, detalle[], reaccionesRequeridas,
  //   programaHabilitado, antiguedadHoras, expiraDias }
  static Future<Map<String, dynamic>> getEstado(String menuCodigo) async {
    final data = await ApiClient.instance.get('/api/v1/menus/$menuCodigo/invitaciones');
    if (data is! Map) throw Exception('Error al cargar las invitaciones del menú');
    return Map<String, dynamic>.from(data);
  }

  // PUT /api/v1/menus/:codigo/invitaciones/toggle → { invActivo } (solo el dueño)
  static Future<Map<String, dynamic>> toggleActivo(String menuCodigo) async {
    final data = await ApiClient.instance.put('/api/v1/menus/$menuCodigo/invitaciones/toggle');
    if (data is! Map) throw Exception('Error al cambiar el estado del enlace');
    return Map<String, dynamic>.from(data);
  }
}
