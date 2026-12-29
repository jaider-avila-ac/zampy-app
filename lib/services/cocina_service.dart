import '../modules/cocina/models/pedido_cocina.dart';
import 'api_client.dart';

// Equivalente a src/services/cocinaService.js.
class CocinaService {
  CocinaService._();

  static String _base(String menu) => '/api/v1/cocina/$menu';

  /// Todo lo que falta entregar: rondas de las mesas y domicilios.
  static Future<List<PedidoCocina>> tablero(String menu) async {
    final data = await ApiClient.instance.get('${_base(menu)}/pedidos');
    return [
      if (data is List)
        for (final p in data.whereType<Map>()) PedidoCocina.fromJson(Map<String, dynamic>.from(p)),
    ];
  }

  static Future<void> cambiarEstado(String menu, PedidoCocina pedido, String estado) async {
    final ruta = pedido.esDomicilio ? 'domicilios' : 'mesas';
    await ApiClient.instance.patch('${_base(menu)}/$ruta/${pedido.codigo}/estado', body: {'estado': estado});
  }
}
