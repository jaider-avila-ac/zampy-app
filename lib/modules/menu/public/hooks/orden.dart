import 'package:flutter/foundation.dart';

import '../../../../services/pedido_service.dart';
import '../../../orders/utils/order_items.dart';

/// Lo que se envía al confirmar una orden. El mismo pedido reenviado (mala señal, doble toque) conserva su
/// [requestId] y el servidor no lo repite.
/// [premio]: el que se lleva con sus puntos.
typedef PedidoNuevo = ({String requestId, List<Map<String, dynamic>> items, String? nota, String? premio});

/// La orden de una mesa antes de enviarla: la del mesero o la de un cliente en la mesa (equivale a useOrden.js). Va
/// aparte del carrito, que es de la cuenta y de un menú, no de una mesa. [clave]: para no perderla si se sale del menú
/// y se vuelve; sin clave vive solo mientras la pantalla está abierta.
class Orden extends ChangeNotifier {
  Orden({this.clave}) : _items = _guardadas[clave] ?? const [];

  static final _guardadas = <String, List<Map<String, dynamic>>>{};

  static void olvidar(String clave) => _guardadas.remove(clave);

  final String? clave;
  List<Map<String, dynamic>> _items;
  String _requestId = _nuevoId();
  bool _cerrada = false;

  static String _nuevoId() => PedidoService.nuevoRequestId('ronda');

  List<Map<String, dynamic>> get items => _items;
  num get total => calculateOrderTotal(_items);
  int get cantidad => _items.fold<int>(0, (s, i) => s + ((i['quantity'] as num?)?.toInt() ?? 0));

  void agregar(Map<String, dynamic> item) => _cambiar(addConfiguredOrderItem(_items, item));

  void cambiarCantidad(String key, int delta) => _cambiar([
        for (final i in _items)
          if (buildOrderItemKey(i) != key)
            i
          else if (((i['quantity'] as num?) ?? 0) + delta > 0)
            {...i, 'quantity': ((i['quantity'] as num?) ?? 0) + delta},
      ]);

  void quitar(String key) => _cambiar(_items.where((i) => buildOrderItemKey(i) != key).toList());

  void vaciar() => _cambiar(const []);

  /// Cambió algo que acompaña a la orden (la nota, el premio): lo que se envíe ya es otro pedido.
  void esOtroPedido() => _requestId = _nuevoId();

  PedidoNuevo paraEnviar({String nota = '', String? premio}) => (
        requestId: _requestId,
        items: _items.map(toOrderItemPayload).toList(),
        nota: nota.trim().isEmpty ? null : nota.trim(),
        premio: premio,
      );

  void _cambiar(List<Map<String, dynamic>> nuevos) {
    _items = nuevos;
    esOtroPedido();
    final c = clave;
    if (c != null) nuevos.isEmpty ? _guardadas.remove(c) : _guardadas[c] = nuevos;
    if (!_cerrada) notifyListeners(); // pudo terminar de enviarse después de salir del menú
  }

  @override
  void dispose() {
    _cerrada = true;
    super.dispose();
  }
}
