import '../modules/menu/public/hooks/orden.dart' show PedidoNuevo;
import 'api_client.dart';
import 'clave_mesa.dart';

// El cliente en la mesa, con o sin cuenta (equivale a mesaClienteService.js). A quien tiene la sesión abierta lo
// reconoce su sesión; al invitado, la clave de su celular.

class MesaClienteService {
  MesaClienteService._();

  static Future<Map<String, dynamic>> _pedir(String metodo, String qr, [String ruta = '', Object? cuerpo]) async {
    final r = await ApiClient.instance.request(
      metodo,
      '/api/v1/mesa/${Uri.encodeComponent(qr)}$ruta',
      body: cuerpo,
      headers: await ClaveMesa.encabezados(),
      alResponder: ClaveMesa.recibir,
    );
    return r is Map ? Map<String, dynamic>.from(r) : const {};
  }

  /// → { estado, negocio, logoUrl, mesa, menuSlug, miNombre, invitado }
  static Future<Map<String, dynamic>> estado(String qr) => _pedir('GET', qr);

  static Future<void> solicitar(String qr) => _pedir('POST', qr, '/solicitud');

  /// [nombre] null: entra con el de su cuenta.
  static Future<Map<String, dynamic>> entrar(String qr, String? nombre) => _pedir('POST', qr, '/entrar', {'nombre': nombre});

  /// → { mesa, total, pagado, saldo, pedidos }
  static Future<Map<String, dynamic>> cuenta(String qr) => _pedir('GET', qr, '/cuenta');

  static Future<void> pedir(String qr, PedidoNuevo pedido) => _pedir('POST', qr, '/pedidos', {
        'requestId': pedido.requestId,
        'items': pedido.items,
        'nota': ?pedido.nota,
        'premio': ?pedido.premio,
      });

  static Future<void> cancelar(String qr, String pedido) => _pedir('POST', qr, '/pedidos/$pedido/cancelar');
}
