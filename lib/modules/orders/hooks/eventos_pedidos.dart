import 'dart:async';

import '../../../context/notificacion_context.dart';

/// Llama a [alEvento] cuando llega por WebSocket un evento de pedidos de este menú (nuevo pedido, ronda, mesa abierta
/// o cerrada…); los de otros menús se ignoran. Los que lleguen mientras [alEvento] termina se juntan en una sola llamada
/// al final: en la hora pico cada pantalla consulta de a una vez y siempre queda con lo último (equivale a
/// useEventosPedidos de React). Llamar a [cerrar] en dispose.
class EventosPedidos {
  EventosPedidos(this._notificaciones, this.menu, this.alEvento) : _visto = _notificaciones.pedidosSeq {
    _notificaciones.addListener(_revisar);
  }

  final NotificacionContext _notificaciones;
  final String menu;
  final FutureOr<void> Function() alEvento;
  int _visto;
  bool _ocupado = false;
  bool _pendiente = false;
  bool _cerrado = false;

  void _revisar() {
    final seq = _notificaciones.pedidosSeq;
    if (seq == _visto) return; // cambió otra cosa del contexto (badge, suscripción…)
    _visto = seq;
    final deMenu = _notificaciones.pedidosMenuCodigo;
    if (deMenu != null && deMenu != menu) return;
    _pendiente = true;
    _atender();
  }

  Future<void> _atender() async {
    if (_ocupado) return;
    _ocupado = true;
    try {
      while (_pendiente && !_cerrado) {
        _pendiente = false;
        try {
          await alEvento();
        } catch (_) {
          // cada pantalla muestra sus propios errores
        }
      }
    } finally {
      _ocupado = false;
    }
  }

  void cerrar() {
    _cerrado = true;
    _notificaciones.removeListener(_revisar);
  }
}
