import 'dart:async';

import 'package:flutter/widgets.dart';

/// Repite [tarea] cada cierto tiempo mientras la app está a la vista, y apenas vuelve a estarlo (equivale a
/// useCadaTanto.js). Llamar a [cerrar] en dispose.
class CadaTanto with WidgetsBindingObserver {
  CadaTanto(Duration cada, this.tarea) {
    WidgetsBinding.instance.addObserver(this);
    _reloj = Timer.periodic(cada, (_) {
      if (_visible) tarea();
    });
  }

  final void Function() tarea;
  late final Timer _reloj;
  bool _visible = true;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final antes = _visible;
    _visible = state == AppLifecycleState.resumed;
    if (_visible && !antes) tarea();
  }

  void cerrar() {
    _reloj.cancel();
    WidgetsBinding.instance.removeObserver(this);
  }
}
