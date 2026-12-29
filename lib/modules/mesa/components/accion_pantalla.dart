import 'package:flutter/material.dart';

import '../../../shared/accion.dart';

/// El botón de una pantalla de entrada, con su error debajo.
class AccionPantalla extends StatefulWidget {
  const AccionPantalla({super.key, required this.texto, required this.accion, this.icono, this.activo = true});

  final String texto;
  final IconData? icono;
  final bool activo;
  final Future<void> Function() accion;

  @override
  State<AccionPantalla> createState() => _AccionPantallaState();
}

class _AccionPantallaState extends State<AccionPantalla> with Accion {
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.icon(
            onPressed: enviando || !widget.activo ? null : () => intentar(widget.accion),
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 48),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: enviando
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : widget.icono == null
                    ? null
                    : Icon(widget.icono, size: 18),
            label: Text(widget.texto),
          ),
          avisoDeAccion(align: TextAlign.center),
        ],
      );
}
