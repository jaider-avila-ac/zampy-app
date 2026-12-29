import 'package:flutter/foundation.dart';

import '../../../services/mesa_service.dart';
import '../../orders/hooks/pagina_cursor.dart' show mensaje;
import '../../orders/models/pago_nuevo.dart';
import '../../orders/models/pedido_negocio.dart' show toNum;
import '../../orders/utils/formato.dart';

/// Resultado de una acción: qué avisar (vacío = nada) y si salió bien.
typedef ResultadoAccion = ({bool ok, String aviso});

/// Lo que el mesero hace en la mesa que está viendo (equivale a useAccionesMesero.js). [alCambiar]: recargar la cuenta
/// y la lista de mesas. [agregar] y [registrarPago] lanzan el error: la hoja desde donde se llaman lo muestra y queda
/// abierta para corregir.
class AccionesMesero extends ChangeNotifier {
  AccionesMesero(this.menu, this.mesa, {required this.alCambiar});

  final String menu;
  final String mesa;
  final VoidCallback alCambiar;
  String? actualizando; // código del pedido que cambia de estado
  bool cerrando = false;
  bool _cerrado = false;

  Future<ResultadoAccion> cambiarEstadoRonda(String ronda, String estado) async {
    actualizando = ronda;
    _avisar();
    final r = await _intentar(() async {
      await MesaService.cambiarEstadoRonda(menu, ronda, estado);
      return '';
    }, 'No se pudo actualizar el pedido');
    actualizando = null;
    _avisar();
    return r;
  }

  Future<ResultadoAccion> cerrar(String cuenta) async {
    cerrando = true;
    _avisar();
    final r = await _intentar(() async {
      final resp = await MesaService.cerrarCuenta(menu, mesa, cuenta);
      return 'Cuenta cerrada · ${precio(toNum(resp['totalCerrado']))}';
    }, 'No se pudo cerrar la cuenta');
    cerrando = false;
    _avisar();
    return r;
  }

  Future<ResultadoAccion> cancelar(String cuenta) => _intentar(() async {
        final resp = await MesaService.cancelarCuenta(menu, mesa, cuenta);
        return resp['mesaLibre'] == true
            ? 'Cuenta cancelada. La mesa quedó libre.'
            : 'Cuenta cancelada. Quedan otras cuentas abiertas en la mesa.';
      }, 'No se pudo cancelar la cuenta');

  /// Un pedido nuevo en [cuenta], o en una nueva si la mesa está libre.
  Future<void> agregar(String? cuenta, String requestId, List<Map<String, dynamic>> items) async {
    await MesaService.agregarRonda(menu, mesa, requestId: requestId, items: items, cuenta: cuenta);
    alCambiar();
  }

  Future<void> registrarPago(String cuenta, PagoNuevo pago) async {
    await MesaService.registrarPago(menu, mesa, cuenta, pago);
    alCambiar();
  }

  Future<ResultadoAccion> _intentar(Future<String> Function() accion, String siFalla) async {
    try {
      final aviso = await accion();
      alCambiar();
      return (ok: true, aviso: aviso);
    } catch (e) {
      return (ok: false, aviso: mensaje(e, '$siFalla. Intenta de nuevo.'));
    }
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
