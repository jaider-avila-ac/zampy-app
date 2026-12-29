import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../shared/contador.dart';
import '../../../orders/components/comun/envio.dart';
import '../../../orders/components/comun/hoja_formulario.dart';
import '../../../orders/models/mesa.dart';

/// Cuántas personas pueden usar el QR de la mesa: al activarla (si no tiene capacidad) o al sumar un puesto.
class CupoSheet extends StatefulWidget {
  const CupoSheet({super.key, required this.mesa, required this.onGuardar});

  final Mesa mesa;
  final Future<void> Function(int cupo) onGuardar;

  @override
  State<CupoSheet> createState() => _CupoSheetState();
}

class _CupoSheetState extends State<CupoSheet> with Envio {
  late final _activo = widget.mesa.qrActivo;
  late int _cupo = _activo?.cupo ?? widget.mesa.capacidad ?? 2;

  @override
  Widget build(BuildContext context) => HojaFormulario(
        titulo: widget.mesa.nombre,
        children: [
          const Text('¿Cuántas personas hay en la mesa?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
          const SizedBox(height: 16),
          Center(
            child: Contador(
              etiqueta: 'Personas',
              valor: _cupo,
              min: max(1, _activo?.personas ?? 1),
              max: 100,
              onCambiar: (v) => setState(() => _cupo = v),
            ),
          ),
          avisoDeEnvio(),
          BotonGuardar(
            texto: _activo == null ? 'Activar QR' : 'Guardar',
            guardando: enviando,
            onPressed: () => enviar(() => widget.onGuardar(_cupo)),
          ),
        ],
      );
}
