import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';
import '../../../../shared/borrador.dart';
import '../../hooks/pagina_cursor.dart' show mensaje;

/// Enviar un formulario de una hoja: evita el doble envío, muestra el error sin cerrarla y, si sale bien, la cierra
/// devolviendo lo que entregue la acción, o true (equivale a useEnvio de React).
mixin Envio<T extends StatefulWidget> on State<T> {
  bool enviando = false;
  String? _errorEnvio;

  Future<void> enviar(Future<Object?> Function() accion, {String siFalla = 'No se pudo guardar. Intenta de nuevo.'}) async {
    if (enviando) return;
    setState(() {
      enviando = true;
      _errorEnvio = null;
    });
    try {
      final resultado = await accion();
      if (this case final ConBorrador formulario) formulario.borradorGuardado();
      if (mounted) Navigator.pop(context, resultado ?? true);
    } catch (e) {
      if (mounted) {
        setState(() {
          enviando = false;
          _errorEnvio = mensaje(e, siFalla);
        });
      }
    }
  }

  /// El error del último intento, encima del botón.
  Widget avisoDeEnvio() => _errorEnvio == null
      ? const SizedBox(height: 16)
      : Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(_errorEnvio!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.kRed)),
        );
}
