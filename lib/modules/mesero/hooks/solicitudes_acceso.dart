import 'package:flutter/foundation.dart';

import '../../../context/notificacion_context.dart';
import '../../orders/models/mesa.dart';

/// Nombres de las mesas donde un cliente escaneó el QR y pidió que lo activen (equivale a useSolicitudesAcceso.js).
/// Llegan en vivo; dejan de estar pendientes cuando la mesa se activa.
class SolicitudesAcceso extends ChangeNotifier {
  SolicitudesAcceso(this._notificaciones, this.menu) {
    final ultimo = _notificaciones.ultimoAviso;
    // al volver de tomar un pedido todavía se muestra la que llegó mientras tanto
    if (ultimo != null && DateTime.now().difference(ultimo.recibido) >= _vigencia) _visto = ultimo;
    _notificaciones.addListener(_revisar);
    _revisar();
  }

  static const _vigencia = Duration(minutes: 2);

  final NotificacionContext _notificaciones;
  final String menu;
  final _pedidas = <String>{};
  AvisoRecibido? _visto;

  bool pide(Mesa mesa) => mesa.qrActivo == null && _pedidas.contains(mesa.nombre);

  /// Las que ya se activaron quedan atendidas: si se vuelven a bloquear no reaparece el aviso viejo.
  void alActualizar(List<Mesa> mesas) {
    for (final m in mesas) {
      if (m.qrActivo != null) _pedidas.remove(m.nombre);
    }
  }

  void _revisar() {
    final ultimo = _notificaciones.ultimoAviso;
    if (ultimo == null || ultimo == _visto) return;
    _visto = ultimo;
    if (ultimo.tipo != 'MESA_SOLICITA_ACCESO' || ultimo.menu != menu) return;
    _pedidas.add(ultimo.entidad);
    notifyListeners();
  }

  @override
  void dispose() {
    _notificaciones.removeListener(_revisar);
    super.dispose();
  }
}
