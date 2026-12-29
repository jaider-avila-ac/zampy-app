import 'package:flutter/foundation.dart';

import '../../../services/pedido_service.dart';
import '../../orders/hooks/pagina_cursor.dart' show mensaje;
import '../../orders/models/pedido_negocio.dart' show Repartidor;
import '../models/pedido_cocina.dart';

/// Lo que solo hacen el dueño y los editores con un domicilio del tablero: ponerle repartidor, entregarlo o cancelarlo
/// (equivale a useGestionDomicilios.js). A la cocina el servidor no le manda la entrega, así que nada de esto le aparece.
class UseGestionDomicilios extends ChangeNotifier {
  UseGestionDomicilios(this.menu, {required this.recargar});

  final String menu;
  final Future<void> Function() recargar;

  List<Repartidor> repartidores = const [];
  bool guardando = false;
  String? error;
  bool _traidos = false; // los repartidores
  bool _cerrado = false;

  /// Al ver el primer domicilio que puede gestionar, trae a los repartidores (una sola vez).
  Future<void> prepararPara(List<PedidoCocina> tablero) async {
    if (_traidos || !tablero.any((p) => p.entrega != null)) return;
    _traidos = true;
    try {
      repartidores = (await PedidoService.repartidoresDelMenu(menu)).map(Repartidor.fromJson).toList();
      _avisar();
    } catch (_) {
      _traidos = false; // se intenta de nuevo con la próxima actualización
    }
  }

  void limpiarError() {
    error = null;
    _avisar();
  }

  Future<void> asignar(PedidoCocina pedido, String repartidor) =>
      _guardar(() => PedidoService.asignarRepartidor(pedido.codigo, repartidor), 'No se pudo asignar el repartidor.');

  Future<void> terminar(PedidoCocina pedido, String estado) =>
      _guardar(() => PedidoService.cambiarEstado(pedido.codigo, estado), 'No se pudo actualizar el pedido.');

  Future<void> _guardar(Future<void> Function() accion, String generico) async {
    if (guardando) return;
    guardando = true;
    error = null;
    _avisar();
    try {
      await accion();
    } catch (e) {
      error = mensaje(e, generico);
    }
    await recargar();
    guardando = false;
    _avisar();
  }

  void _avisar() {
    if (!_cerrado) notifyListeners();
  }

  @override
  void dispose() {
    _cerrado = true;
    super.dispose();
  }
}
