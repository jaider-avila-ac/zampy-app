import 'package:flutter/foundation.dart';

import '../../../services/mesa_service.dart';
import '../../orders/hooks/pagina_cursor.dart' show mensaje;
import '../../orders/models/mesa.dart';

/// Activar el QR de una mesa para su capacidad, cambiar cuántas personas pueden usarlo o bloquearlo (equivale a
/// useActivacionQr.js). [activar] y [bloquear] devuelven el error por avisar, o null.
class ActivacionQr extends ChangeNotifier {
  ActivacionQr(this.menu, {required this.alCambiar});

  final String menu;
  final VoidCallback alCambiar;
  String? ocupada; // código de la mesa que se está activando o bloqueando
  bool _cerrado = false;

  Future<String?> activar(Mesa mesa) =>
      _hacer(mesa, () => MesaService.activarQr(menu, mesa.codigo), 'No se pudo activar el QR. Intenta de nuevo.');

  Future<String?> bloquear(Mesa mesa) =>
      _hacer(mesa, () => MesaService.bloquearQr(menu, mesa.codigo), 'No se pudo bloquear el QR. Intenta de nuevo.');

  /// Lanza el error: la hoja lo muestra y queda abierta.
  Future<void> guardarCupo(Mesa mesa, int cupo) async {
    await (mesa.qrActivo == null
        ? MesaService.activarQr(menu, mesa.codigo, cupo: cupo)
        : MesaService.cambiarCupo(menu, mesa.codigo, cupo));
    alCambiar();
  }

  Future<String?> _hacer(Mesa mesa, Future<void> Function() accion, String siFalla) async {
    ocupada = mesa.codigo;
    _avisar();
    try {
      await accion();
      alCambiar();
      return null;
    } catch (e) {
      return mensaje(e, siFalla);
    } finally {
      ocupada = null;
      _avisar();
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
