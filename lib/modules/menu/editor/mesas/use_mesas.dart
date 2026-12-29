import 'package:flutter/foundation.dart';

import '../../../../services/mesa_service.dart';
import '../../../orders/hooks/pagina_cursor.dart' show mensaje;
import '../../../orders/models/mesa.dart';

/// Mesas del menú: carga, refresco silencioso (eventos en vivo) y las acciones de la lista (equivale a useMesas.js).
/// Las acciones lanzan el error para que quien confirma decida cómo mostrarlo.
class UseMesas extends ChangeNotifier {
  UseMesas(this.menu);

  final String menu;
  List<Mesa> mesas = const [];
  bool cargando = true;
  String? error;
  bool _cerrado = false;

  Future<void> cargar({bool silencioso = false}) async {
    if (!silencioso) {
      cargando = true;
      error = null;
      _avisar();
    }
    try {
      _ordenar((await MesaService.listar(menu)).map(Mesa.fromJson).toList());
    } catch (e) {
      if (!silencioso) error = mensaje(e, 'Error al cargar mesas');
    } finally {
      cargando = false;
      _avisar();
    }
  }

  /// Primero las que se usan; dentro de cada grupo, en orden natural (Mesa 2 antes que Mesa 10).
  void _ordenar(List<Mesa> lista) =>
      mesas = lista..sort((a, b) => a.activo == b.activo ? compararNombres(a.nombre, b.nombre) : (a.activo ? -1 : 1));

  void guardada(Mesa mesa) {
    _ordenar([...mesas.where((m) => m.codigo != mesa.codigo), mesa]);
    _avisar();
  }

  Future<void> eliminar(Mesa mesa) async {
    await MesaService.eliminar(menu, mesa.codigo);
    mesas = mesas.where((m) => m.codigo != mesa.codigo).toList();
    _avisar();
  }

  Future<void> alternar(Mesa mesa) async =>
      guardada(Mesa.fromJson(await MesaService.cambiarActivo(menu, mesa.codigo, !mesa.activo)));

  /// Devuelve la mesa con su QR nuevo.
  Future<Mesa> cambiarQr(Mesa mesa) async {
    final cambiada = Mesa.fromJson(await MesaService.cambiarQr(menu, mesa.codigo));
    guardada(cambiada);
    return cambiada;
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
