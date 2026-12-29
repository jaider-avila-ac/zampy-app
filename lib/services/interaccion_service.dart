import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api.dart';
import 'api_client.dart';

// Equivalente a src/services/interaccionService.js en React

class ResenasPage {
  final List<dynamic> items;
  final String? siguiente;

  const ResenasPage({required this.items, this.siguiente});

  factory ResenasPage.fromJson(dynamic data) {
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      return ResenasPage(
        items: (map['items'] as List? ?? []).toList(),
        siguiente: map['siguiente']?.toString(),
      );
    }
    if (data is List) return ResenasPage(items: data);
    return const ResenasPage(items: []);
  }
}

class NotificacionesPage {
  final List<dynamic> items;
  final String? siguiente;

  const NotificacionesPage({required this.items, this.siguiente});

  factory NotificacionesPage.fromJson(dynamic data) {
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      return NotificacionesPage(
        items: (map['items'] as List? ?? []).toList(),
        siguiente: map['siguiente']?.toString(),
      );
    }
    if (data is List) return NotificacionesPage(items: data);
    return const NotificacionesPage(items: []);
  }
}

/// Un motivo para reportar; el texto lo da el backend.
class MotivoReporte {
  const MotivoReporte(this.codigo, this.texto);
  final String codigo;
  final String texto;
}

class InteraccionService {
  InteraccionService._();

  // ── Reportes al administrador y bloqueos ─────────────────────────────────
  static Future<List<MotivoReporte>> motivosReporte() async {
    final lista = await ApiClient.instance.get('/api/v1/interacciones/motivos-reporte') as List;
    return [for (final m in lista) MotivoReporte(m['codigo'] as String, m['texto'] as String)];
  }

  /// Sin [resena] se reporta el menú.
  static Future<void> reportar(String slug, {required String motivo, String? detalle, String? resena}) =>
      ApiClient.instance.post('/api/v1/interacciones/menu/$slug/reportar',
          body: {'motivo': motivo, 'detalle': detalle, 'resena': resena});

  /// { items, siguiente }: lo que reportó la persona, con su estado y resultado.
  static Future<Map<String, dynamic>> misReportes({String? despues}) async => Map<String, dynamic>.from(
      await ApiClient.instance.get('/api/v1/interacciones/mis-reportes', query: {'despues': ?despues}) as Map);

  static String _bloqueo(String slug, String resena) =>
      '/api/v1/interacciones/menu/$slug/resena/$resena/bloquear-autor';

  static Future<void> bloquearAutor(String slug, String resena) => ApiClient.instance.post(_bloqueo(slug, resena));

  static Future<void> desbloquearAutor(String slug, String resena) => ApiClient.instance.delete(_bloqueo(slug, resena));

  // POST /api/v1/interacciones/menu/:slug/me-encanta
  static Future<Map<String, dynamic>?> toggleEncanta(String slug) async {
    try {
      final headers = ApiClient.instance.cabecerasSesion;
      final res = await http
          .post(
            Uri.parse('$kApiBase/api/v1/interacciones/menu/$slug/me-encanta'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 204) return null;
      if (res.statusCode < 200 || res.statusCode >= 300) return null;
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  // GET /api/v1/interacciones/mis-encantados
  static Future<List<String>> misEncantados() async {
    try {
      final headers = ApiClient.instance.cabecerasSesion;
      if (!headers.containsKey('Authorization')) return [];
      final res = await http
          .get(
            Uri.parse('$kApiBase/api/v1/interacciones/mis-encantados'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return [];
      final list = jsonDecode(res.body) as List;
      return list.map((e) => e.toString()).toList();
    } catch (_) {
      return [];
    }
  }

  // GET /api/v1/interacciones/mis-productos-encantados
  static Future<List<String>> misProductosEncantados() async {
    try {
      final headers = ApiClient.instance.cabecerasSesion;
      if (!headers.containsKey('Authorization')) return [];
      final res = await http
          .get(
            Uri.parse(
              '$kApiBase/api/v1/interacciones/mis-productos-encantados',
            ),
            headers: headers,
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return [];
      final list = jsonDecode(res.body) as List;
      return list.map((e) => e.toString()).toList();
    } catch (_) {
      return [];
    }
  }

  // POST /api/v1/interacciones/menu/:slug/productos/:codigo/me-encanta
  static Future<Map<String, dynamic>?> toggleEncantaProducto(
    String slug,
    String codigo,
  ) async {
    try {
      final headers = ApiClient.instance.cabecerasSesion;
      final res = await http
          .post(
            Uri.parse(
              '$kApiBase/api/v1/interacciones/menu/$slug/productos/$codigo/me-encanta',
            ),
            headers: headers,
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 204) return null;
      if (res.statusCode < 200 || res.statusCode >= 300) return null;
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  // GET /api/v1/public/menu/:slug/resumen
  static Future<Map<String, dynamic>?> getResumen(String slug) async {
    try {
      final res = await http
          .get(Uri.parse('$kApiBase/api/v1/public/menu/$slug/resumen'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return null;
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  // GET /api/v1/public/menu/:slug/resenas?despues=
  static Future<ResenasPage> getResenas(String slug, {String? despues}) async {
    try {
      final uri = Uri.parse('$kApiBase/api/v1/public/menu/$slug/resenas')
          .replace(
            queryParameters: despues == null || despues.isEmpty
                ? null
                : {'despues': despues},
          );
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return const ResenasPage(items: []);
      return ResenasPage.fromJson(jsonDecode(res.body));
    } catch (_) {
      return const ResenasPage(items: []);
    }
  }

  // GET /api/v1/interacciones/menu/:slug/resenas?despues= (con auth — esPropia)
  static Future<ResenasPage> misResenas(String slug, {String? despues}) async {
    try {
      final headers = ApiClient.instance.cabecerasSesion;
      final uri = Uri.parse('$kApiBase/api/v1/interacciones/menu/$slug/resenas')
          .replace(
            queryParameters: despues == null || despues.isEmpty
                ? null
                : {'despues': despues},
          );
      final res = await http
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return const ResenasPage(items: []);
      return ResenasPage.fromJson(jsonDecode(res.body));
    } catch (_) {
      return const ResenasPage(items: []);
    }
  }

  // POST /api/v1/interacciones/menu/:slug/resena
  static Future<Map<String, dynamic>?> crearResena(
    String slug,
    String texto,
  ) async {
    try {
      final headers = ApiClient.instance.cabecerasSesion;
      final res = await http
          .post(
            Uri.parse('$kApiBase/api/v1/interacciones/menu/$slug/resena'),
            headers: headers,
            body: jsonEncode({'texto': texto}),
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 204) return null;
      if (res.statusCode < 200 || res.statusCode >= 300) {
        final body = res.body;
        String msg = 'Error ${res.statusCode}';
        try {
          msg = (jsonDecode(body) as Map)['message'] as String? ?? msg;
        } catch (_) {}
        throw Exception(msg);
      }
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (e) {
      rethrow;
    }
  }

  // DELETE /api/v1/interacciones/menu/:slug/resena
  static Future<void> eliminarResena(String slug) async {
    try {
      final headers = ApiClient.instance.cabecerasSesion;
      await http
          .delete(
            Uri.parse('$kApiBase/api/v1/interacciones/menu/$slug/resena'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 10));
    } catch (_) {}
  }

  // GET /api/v1/interacciones/menu/:slug/me-encanta (estado del usuario actual)
  static Future<Map<String, dynamic>?> estadoEncanta(String slug) async {
    try {
      final headers = ApiClient.instance.cabecerasSesion;
      if (!headers.containsKey('Authorization')) return null;
      final res = await http
          .get(
            Uri.parse('$kApiBase/api/v1/interacciones/menu/$slug/me-encanta'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return null;
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  // POST /api/v1/interacciones/menu/:slug/productos/:prodId/calificar
  static Future<Map<String, dynamic>?> calificar(
    String slug,
    String prodId,
    int estrellas,
  ) async {
    try {
      final headers = ApiClient.instance.cabecerasSesion;
      final res = await http
          .post(
            Uri.parse(
              '$kApiBase/api/v1/interacciones/menu/$slug/productos/$prodId/calificar',
            ),
            headers: headers,
            body: jsonEncode({'estrellas': estrellas}),
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 204) return null;
      if (res.statusCode < 200 || res.statusCode >= 300) return null;
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  // GET /api/v1/interacciones/menu/:slug/productos/:prodId/mi-calificacion
  static Future<Map<String, dynamic>?> miCalificacion(
    String slug,
    String prodId,
  ) async {
    try {
      final headers = ApiClient.instance.cabecerasSesion;
      if (!headers.containsKey('Authorization')) return null;
      final res = await http
          .get(
            Uri.parse(
              '$kApiBase/api/v1/interacciones/menu/$slug/productos/$prodId/mi-calificacion',
            ),
            headers: headers,
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return null;
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  // GET /api/v1/notificaciones/sin-leer
  static Future<int> getSinLeer() async {
    try {
      final headers = ApiClient.instance.cabecerasSesion;
      if (!headers.containsKey('Authorization')) return 0;
      final res = await http
          .get(
            Uri.parse('$kApiBase/api/v1/notificaciones/sin-leer'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return 0;
      final data = jsonDecode(res.body);
      if (data is int) return data;
      if (data is Map) return (data['count'] as num?)?.toInt() ?? 0;
      return 0;
    } catch (_) {
      return 0;
    }
  }

  // GET /api/v1/notificaciones?despues=... — { items, siguiente }
  static Future<NotificacionesPage> getNotificaciones({
    String? despues,
    int? limite,
  }) async {
    final headers = ApiClient.instance.cabecerasSesion;
    if (!headers.containsKey('Authorization')) {
      throw Exception('Sesión expirada');
    }
    final query = <String, String>{
      if (despues != null && despues.isNotEmpty) 'despues': despues,
      if (limite != null) 'limite': '$limite',
    };
    final uri = Uri.parse(
      '$kApiBase/api/v1/notificaciones',
    ).replace(queryParameters: query.isEmpty ? null : query);
    final res = await http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 15));
    if (res.statusCode == 401) throw Exception('Sesión expirada');
    if (res.statusCode < 200 || res.statusCode >= 300) {
      String msg = 'Error ${res.statusCode}';
      try {
        msg = (jsonDecode(res.body) as Map)['message'] as String? ?? msg;
      } catch (_) {}
      throw Exception(msg);
    }
    if (res.body.isEmpty) return const NotificacionesPage(items: []);
    return NotificacionesPage.fromJson(jsonDecode(res.body));
  }

  // PUT /api/v1/notificaciones/:codigo/leida
  static Future<void> marcarLeida(String id) async {
    final headers = ApiClient.instance.cabecerasSesion;
    if (!headers.containsKey('Authorization')) {
      throw Exception('Sesión expirada');
    }
    final res = await http
        .put(
          Uri.parse('$kApiBase/api/v1/notificaciones/$id/leida'),
          headers: headers,
        )
        .timeout(const Duration(seconds: 10));
    if (res.statusCode < 200 || res.statusCode >= 300) {
      String msg = 'Error ${res.statusCode}';
      try {
        msg = (jsonDecode(res.body) as Map)['message'] as String? ?? msg;
      } catch (_) {}
      throw Exception(msg);
    }
  }

  // PUT /api/v1/notificaciones/leer-todas
  static Future<void> marcarTodasLeidas() async {
    final headers = ApiClient.instance.cabecerasSesion;
    final res = await http
        .put(
          Uri.parse('$kApiBase/api/v1/notificaciones/leer-todas'),
          headers: headers,
        )
        .timeout(const Duration(seconds: 10));
    if (res.statusCode < 200 || res.statusCode >= 300) {
      String msg = 'Error ${res.statusCode}';
      try {
        msg = (jsonDecode(res.body) as Map)['message'] as String? ?? msg;
      } catch (_) {}
      throw Exception(msg);
    }
  }

  // DELETE /api/v1/notificaciones/:id
  static Future<void> eliminarNotificacion(String id) async {
    try {
      final headers = ApiClient.instance.cabecerasSesion;
      await http
          .delete(
            Uri.parse('$kApiBase/api/v1/notificaciones/$id'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 10));
    } catch (_) {}
  }
}
