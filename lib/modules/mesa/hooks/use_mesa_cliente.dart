import 'package:flutter/foundation.dart';

import '../../../services/api_client.dart';
import '../../../services/mesa_cliente_service.dart';
import '../../../shared/cada_tanto.dart';
import '../../orders/hooks/pagina_cursor.dart' show mensaje;
import '../models/mesa_cliente.dart';

/// En qué va este celular con la mesa del enlace (equivale a useMesaCliente.js). Afuera se consulta cada tanto, para
/// que la pantalla se abra sola cuando el mesero activa la mesa.
class UseMesaCliente extends ChangeNotifier {
  UseMesaCliente(this.qr) {
    _reloj = CadaTanto(const Duration(seconds: 5), () {
      if (mesa?.dentro != true) cargar();
    });
  }

  final String qr;
  late final CadaTanto _reloj;
  MesaCliente? mesa;
  String? error; // solo si nunca se pudo abrir
  bool noExiste = false;
  bool seCerro = false; // estaba adentro y la mesa se cerró
  bool _conSesion = false;
  int _turno = 0; // la última respuesta manda: una vieja no pisa a la nueva
  bool _cerrado = false;

  /// Al iniciar o cerrar sesión cambia quién es.
  void conSesion(bool si) {
    _conSesion = si;
    cargar();
  }

  Future<void> cargar() async {
    final turno = ++_turno;
    try {
      final j = await MesaClienteService.estado(qr);
      if (turno == _turno) await _recibir(j);
    } catch (e) {
      if (turno != _turno || mesa != null) return;
      noExiste = e is ApiException && e.status == 404;
      error = mensaje(e, 'Revisa tu conexión e intenta de nuevo.');
      _avisar();
    }
  }

  /// [nombre] null: con el de su cuenta. Lanza si no se puede.
  Future<void> entrar(String? nombre) async {
    final j = await MesaClienteService.entrar(qr, nombre);
    _turno++;
    await _recibir(j);
  }

  Future<void> _recibir(Map<String, dynamic> j) async {
    final nueva = MesaCliente.fromJson(j);
    seCerro = nueva.estado == EstadoMesa.bloqueada && (seCerro || mesa?.dentro == true);
    mesa = nueva;
    error = null;
    noExiste = false;
    _avisar();
    if (_conSesion && nueva.dentro && nueva.invitado) await _vincular();
  }

  // entró como invitado y después inició sesión: sigue siendo la misma persona de la mesa, ahora con su cuenta
  Future<void> _vincular() async {
    try {
      final suya = MesaCliente.fromJson(await MesaClienteService.entrar(qr, null));
      mesa = suya;
      _avisar();
    } catch (_) {
      // sigue como invitado
    }
  }

  void _avisar() {
    if (!_cerrado) notifyListeners();
  }

  @override
  void dispose() {
    _cerrado = true;
    _reloj.cerrar();
    super.dispose();
  }
}
