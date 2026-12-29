import '../../../services/interaccion_service.dart';
import '../../orders/hooks/pagina_cursor.dart';
import '../models/mi_reporte.dart';

class UseMisReportes extends PaginaCursor<MiReporte> {
  @override
  Future<Map<String, dynamic>> pedir(String? cursor) => InteraccionService.misReportes(despues: cursor);

  @override
  List<MiReporte> extraer(Map<String, dynamic> resp) => [
        for (final r in (resp['items'] as List? ?? const []).whereType<Map>()) MiReporte.fromJson(Map<String, dynamic>.from(r)),
      ];

  Future<void> cargar({bool silencioso = false}) =>
      cargarPagina('No se pudieron cargar tus reportes.', silencioso: silencioso);

  Future<void> cargarMas() => cargarMasPagina('No se pudieron cargar más reportes.');
}
