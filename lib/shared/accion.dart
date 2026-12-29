import 'package:flutter/widgets.dart';

import '../modules/orders/hooks/pagina_cursor.dart' show mensaje;

/// Hacer algo con el servidor desde un botón: evita el doble toque y guarda el error para mostrarlo sin perder lo que
/// se ve (equivale a useEnvio de React).
mixin Accion<T extends StatefulWidget> on State<T> {
  bool enviando = false;
  String? errorAccion;

  /// true si salió bien.
  Future<bool> intentar(Future<void> Function() accion, {String siFalla = 'No se pudo. Intenta de nuevo.'}) async {
    if (enviando) return false;
    setState(() {
      enviando = true;
      errorAccion = null;
    });
    try {
      await accion();
      return true;
    } catch (e) {
      errorAccion = mensaje(e, siFalla);
      return false;
    } finally {
      enviando = false;
      if (mounted) setState(() {});
    }
  }

  /// El error del último intento; nada si no hubo.
  Widget avisoDeAccion({TextAlign align = TextAlign.start}) => errorAccion == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(errorAccion!,
              textAlign: align, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFFEF4444))),
        );
}
