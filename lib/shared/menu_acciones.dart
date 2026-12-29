import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Una acción de poco uso. Con [motivo] sale deshabilitada y explica por qué.
class AccionMenu {
  const AccionMenu(this.icono, this.texto, this.onTap, {this.peligro = false, this.motivo});

  final IconData icono;
  final String texto;
  final VoidCallback onTap;
  final bool peligro;
  final String? motivo;
}

/// El botón "⋯" con las acciones de poco uso (equivale a MenuAcciones.jsx).
class MenuAcciones extends StatelessWidget {
  const MenuAcciones({super.key, required this.acciones, this.etiqueta = 'Más opciones'});

  final List<AccionMenu> acciones;
  final String etiqueta;

  @override
  Widget build(BuildContext context) => PopupMenuButton<AccionMenu>(
        tooltip: etiqueta,
        icon: const Icon(Icons.more_horiz, size: 22, color: Color(0xFF64748B)),
        color: Colors.white,
        position: PopupMenuPosition.under,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.kCardBorder),
        ),
        onSelected: (a) => a.onTap(),
        itemBuilder: (_) => [for (final a in acciones) _opcion(a)],
      );

  PopupMenuItem<AccionMenu> _opcion(AccionMenu a) {
    final color = a.motivo != null
        ? const Color(0xFF94A3B8)
        : a.peligro
            ? AppColors.kRed
            : const Color(0xFF334155);
    return PopupMenuItem(
      value: a,
      enabled: a.motivo == null,
      child: Row(children: [
        Icon(a.icono, size: 18, color: color),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(a.texto, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: color)),
              if (a.motivo != null) Text(a.motivo!, style: TextStyle(fontSize: 12, color: color)),
            ],
          ),
        ),
      ]),
    );
  }
}
