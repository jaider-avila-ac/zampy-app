import 'package:flutter/material.dart';

import '../../../../../shared/app_colors.dart';
import '../../../editor/live/editor_models.dart';
import '../comun/guardar.dart';
import 'topes_grupo.dart';

// Equivalente a src/modules/menu/public/edicion/producto/FilaTope.jsx en React.

/// Un tope: nombre, precio, cuántos deja elegir y lo que verá el cliente.
class FilaTope extends StatelessWidget {
  const FilaTope({
    super.key,
    required this.fila,
    required this.grupos,
    required this.onCambio,
    required this.onQuitar,
    this.error,
  });

  final FilaTopeDatos fila;
  final List<LiveGroup> grupos;
  final VoidCallback onCambio;
  final VoidCallback onQuitar;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final resumen = fila.resumen(grupos);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.kCardBorder),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: CampoTexto(
                  etiqueta: 'Nombre',
                  hint: 'Ej: 2 bolas',
                  controller: fila.label,
                  maxLength: 60,
                  error: error,
                  onChanged: (_) => onCambio(),
                ),
              ),
              IconButton(tooltip: 'Quitar', onPressed: onQuitar, icon: const Icon(Icons.delete_outline, size: 18)),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: CampoTexto(
                  etiqueta: 'Precio',
                  hint: 'Ej: 5000',
                  controller: fila.precio,
                  teclado: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => onCambio(),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: CampoTexto(
                  etiqueta: 'Elige hasta',
                  hint: 'Ej: 2',
                  controller: fila.cantidad,
                  teclado: TextInputType.number,
                  onChanged: (_) => onCambio(),
                ),
              ),
            ],
          ),
          if (resumen != null)
            Text(resumen, style: const TextStyle(fontSize: 12, color: AppColors.kTextSecondary)),
        ],
      ),
    );
  }
}
