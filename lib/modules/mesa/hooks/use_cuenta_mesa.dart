import 'package:flutter/foundation.dart';

import '../../../services/api_client.dart';
import '../../../services/mesa_cliente_service.dart';
import '../../../shared/cada_tanto.dart';
import '../../menu/public/hooks/orden.dart' show PedidoNuevo;
import '../models/mesa_cliente.dart';
import 'mesa_en_vivo.dart';

/// La cuenta de la mesa, siempre al día (equivale a useCuentaMesa.js). [alSalir]: la mesa se cerró o retiraron este
/// celular.
class UseCuentaMesa extends ChangeNotifier {
  UseCuentaMesa(this.qr, {required this.alSalir}) {
    _enVivo = MesaEnVivo(qr, (tipo) => tipo == 'MESA_CERRADA' || tipo == 'MESA_RETIRADO' ? alSalir() : recargar())..abrir();
    _reloj = CadaTanto(const Duration(seconds: 20), recargar); // por si el aviso en vivo no llega
    recargar();
  }

  final String qr;
  final VoidCallback alSalir;
  late final MesaEnVivo _enVivo;
  late final CadaTanto _reloj;
  CuentaCliente? cuenta;
  int _turno = 0;
  bool _cerrado = false;

  bool get hayPedidos => cuenta?.pedidos.isNotEmpty ?? false;

  Future<void> recargar() async {
    final turno = ++_turno;
    try {
      final nueva = CuentaCliente.fromJson(await _siSigueDentro(() => MesaClienteService.cuenta(qr)));
      if (turno != _turno || _cerrado) return;
      cuenta = nueva;
      notifyListeners();
    } catch (_) {
      // sin conexión se conserva lo que hay; se reintenta solo
    }
  }

  Future<void> pedir(PedidoNuevo pedido) async {
    await _siSigueDentro(() => MesaClienteService.pedir(qr, pedido));
    await recargar();
  }

  Future<void> cancelar(String pedido) async {
    try {
      await _siSigueDentro(() => MesaClienteService.cancelar(qr, pedido));
    } finally {
      await recargar(); // si no se pudo es porque ya lo están preparando: que se vea
    }
  }

  // si algo de la mesa falla porque ya no está adentro (403), se vuelve a la entrada
  Future<T> _siSigueDentro<T>(Future<T> Function() accion) async {
    try {
      return await accion();
    } on ApiException catch (e) {
      if (e.status == 403 && !_cerrado) alSalir();
      rethrow;
    }
  }

  @override
  void dispose() {
    _cerrado = true;
    _enVivo.cerrar();
    _reloj.cerrar();
    super.dispose();
  }
}
