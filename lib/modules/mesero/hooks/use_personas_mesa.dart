import 'package:flutter/foundation.dart';

import '../../../services/mesa_service.dart';
import '../../orders/hooks/pagina_cursor.dart' show mensaje;
import '../../orders/models/pedido_negocio.dart' show textoONulo;

typedef PersonaMesa = ({String codigo, String nombre});

/// Quiénes están usando el QR de la mesa (equivale a usePersonasMesa.js). [retirar] lanza el error si no se puede.
class UsePersonasMesa extends ChangeNotifier {
  UsePersonasMesa(this.menu, this.mesa);

  final String menu;
  final String mesa;
  List<PersonaMesa>? personas; // null = cargando
  String? error;
  bool _cerrado = false;

  Future<void> cargar() async {
    try {
      personas = [
        for (final p in await MesaService.personasDeMesa(menu, mesa))
          (codigo: '${p['codigo']}', nombre: textoONulo(p['nombre']) ?? 'Sin nombre'),
      ];
      error = null;
    } catch (e) {
      error = mensaje(e, 'No se pudo cargar quiénes están en la mesa.');
    }
    _avisar();
  }

  Future<void> retirar(PersonaMesa persona) async {
    await MesaService.retirarPersona(menu, mesa, persona.codigo);
    personas = personas?.where((p) => p.codigo != persona.codigo).toList();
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
