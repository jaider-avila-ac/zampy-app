import '../../../services/pedido_service.dart';
import '../models/pedido_negocio.dart';
import 'pagina_cursor.dart';

/// Los domicilios ya terminados (entregados o cancelados) de un rango: lista paginada, cuántos fueron y su pago
/// (equivale a useHistorialPedidos.js).
class UseHistorialPedidos extends PaginaCursor<PedidoNegocio> {
  UseHistorialPedidos(this.menu);

  final String menu;
  String _desde = '';
  String _hasta = '';

  MetricasPedidos metricas = const MetricasPedidos();

  @override
  Future<Map<String, dynamic>> pedir(String? cursor) =>
      PedidoService.historialDelMenu(menu, _desde, _hasta, despues: cursor);

  @override
  List<PedidoNegocio> extraer(Map<String, dynamic> resp) => [
        if (resp['pedidos'] is List)
          for (final p in (resp['pedidos'] as List).whereType<Map>()) PedidoNegocio.fromJson(Map<String, dynamic>.from(p)),
      ];

  @override
  void alRecibirPrimera(Map<String, dynamic> resp) => metricas = MetricasPedidos.fromJson(resp);

  Future<void> cargar(String desde, String hasta, {bool silencioso = false}) {
    _desde = desde;
    _hasta = hasta;
    return cargarPagina('No se pudieron cargar los pedidos.', silencioso: silencioso);
  }

  Future<void> cargarMas() => cargarMasPagina('No se pudieron cargar más pedidos.');

  /// Lo guarda ValorPagado; aquí solo se refleja en la lista.
  void valorPagadoGuardado(String codigo, num valor) {
    items = [for (final p in items) p.codigo == codigo ? p.conValorPagado(valor) : p];
    avisar();
  }
}
