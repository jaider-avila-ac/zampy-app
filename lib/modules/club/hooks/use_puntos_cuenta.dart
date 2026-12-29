import 'package:flutter/foundation.dart';

import '../../../services/api_client.dart';
import '../../../services/club_service.dart';
import '../../orders/hooks/pagina_cursor.dart' show mensaje;
import '../models/puntos_cuenta.dart';

/// La cuenta del QR de puntos (equivale a usePuntosCuenta.js). [recargar] al iniciar sesión: puede que ya eran suyos.
class UsePuntosCuenta extends ChangeNotifier {
  UsePuntosCuenta(this.codigo);

  final String codigo;
  PuntosCuenta? cuenta;
  String? error;
  bool noExiste = false;
  bool _cerrado = false;

  Future<void> recargar() async {
    try {
      cuenta = PuntosCuenta.fromJson(await ClubService.puntosDeCuenta(codigo));
      error = null;
    } catch (e) {
      cuenta = null;
      noExiste = e is ApiException && e.status == 404;
      error = mensaje(e, 'Revisa tu conexión e intenta de nuevo.');
    }
    _avisar();
  }

  /// Lanza si no se pudo.
  Future<void> sumar() async {
    cuenta = PuntosCuenta.fromJson(await ClubService.sumarPuntos(codigo));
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
