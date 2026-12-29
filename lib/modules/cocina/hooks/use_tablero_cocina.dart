import 'package:flutter/foundation.dart';

import '../../../services/cocina_service.dart';
import '../../orders/hooks/pagina_cursor.dart' show mensaje;
import '../models/pedido_cocina.dart';

/// Los pedidos de la cocina (equivale a useTableroCocina.js). [pedidos] es null hasta la primera carga.
class UseTableroCocina extends ChangeNotifier {
  UseTableroCocina(this.menu);

  final String menu;
  List<PedidoCocina>? pedidos;
  String? error; // no se pudo traer el tablero
  String? aviso; // no se pudo mover un pedido
  String? moviendo; // código del que se está guardando
  int _turno = 0; // la última respuesta manda
  bool _cerrado = false;

  Future<void> recargar() async {
    final mio = ++_turno;
    try {
      final nuevos = await CocinaService.tablero(menu);
      if (mio != _turno) return;
      pedidos = nuevos;
      error = null;
    } catch (e) {
      if (mio != _turno) return;
      error = mensaje(e, 'No se pudieron cargar los pedidos.');
    }
    _avisar();
  }

  Future<void> mover(PedidoCocina pedido, String estado) async {
    if (moviendo != null) return;
    moviendo = pedido.codigo;
    aviso = null;
    _avisar();
    try {
      await CocinaService.cambiarEstado(menu, pedido, estado);
    } catch (e) {
      aviso = mensaje(e, 'No se pudo mover el pedido.');
    }
    await recargar();
    moviendo = null;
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
