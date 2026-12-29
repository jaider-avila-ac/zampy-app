import 'package:flutter/foundation.dart';

import '../../../services/pedido_service.dart';
import '../models/cuenta_mesa.dart';
import '../models/pedido_negocio.dart' show toNum;
import 'pagina_cursor.dart';

// Cuentas de mesa: las CERRADAS de un rango (histórico) y las abiertas ahora. Nunca se mezclan: cada una viene de su
// propio endpoint y tiene su propio estado (equivale a useCuentasCerradas / useCuentasEnCurso de React).

List<CuentaMesa> _cuentas(Map<String, dynamic> resp) => [
      if (resp['cuentas'] is List)
        for (final c in (resp['cuentas'] as List).whereType<Map>()) CuentaMesa.fromJson(Map<String, dynamic>.from(c)),
    ];

class UseCuentasCerradas extends PaginaCursor<CuentaMesa> {
  UseCuentasCerradas(this.menu);

  final String menu;
  String _desde = '';
  String _hasta = '';
  int cantidad = 0; // las dos, de todo el rango
  num total = 0;
  List<VentaMesero> ventasPorMesero = const [];

  @override
  Future<Map<String, dynamic>> pedir(String? cursor) =>
      PedidoService.cuentasDelMenu(menu, _desde, _hasta, despues: cursor);

  @override
  List<CuentaMesa> extraer(Map<String, dynamic> resp) => _cuentas(resp);

  @override
  void alRecibirPrimera(Map<String, dynamic> resp) {
    cantidad = toNum(resp['cantidadCuentas']).toInt();
    total = toNum(resp['totalFacturado']);
  }

  Future<void> cargar(String desde, String hasta, {bool silencioso = false}) async {
    _desde = desde;
    _hasta = hasta;
    PedidoService.ventasPorMesero(menu, desde, hasta).then((v) {
      ventasPorMesero = v.map(VentaMesero.fromJson).toList();
      avisar();
    }).catchError((_) {
      ventasPorMesero = const [];
    });
    await cargarPagina('No se pudieron cargar las cuentas.', silencioso: silencioso);
  }

  Future<void> cargarMas() => cargarMasPagina('No se pudieron cargar más cuentas.');
}

/// Las cuentas abiertas ahora mismo. Es informativa: si falla no bloquea la pantalla.
class UseCuentasEnCurso extends ChangeNotifier {
  UseCuentasEnCurso(this.menu);

  final String menu;
  List<CuentaMesa> cuentas = const [];
  bool _cerrado = false;

  Future<void> cargar() async {
    try {
      cuentas = _cuentas(await PedidoService.cuentasEnCursoDelMenu(menu));
      if (!_cerrado) notifyListeners();
    } catch (_) {
      // se queda con lo último que se supo
    }
  }

  @override
  void dispose() {
    _cerrado = true;
    super.dispose();
  }
}
