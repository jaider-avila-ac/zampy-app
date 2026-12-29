import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';
import '../../../../shared/responsive.dart';
import 'seccion_atencion.dart';

/// Cocina · Historial · Mesas y QR · Cuentas. En celular se reparten el ancho, sin iconos.
class BarraSecciones extends StatelessWidget {
  const BarraSecciones({super.key, required this.secciones, required this.activa, required this.onElegir});

  final List<SeccionAtencion> secciones;
  final SeccionAtencion activa;
  final ValueChanged<SeccionAtencion> onElegir;

  @override
  Widget build(BuildContext context) {
    final tablet = esTablet(context);
    Widget boton(SeccionAtencion s) {
      final color = s == activa ? AppColors.kBlue : AppColors.kTextSecondary;
      return Semantics(
        button: true,
        selected: s == activa,
        child: InkWell(
          onTap: s == activa ? null : () => onElegir(s),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: 44,
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: tablet ? 20 : 4),
            decoration: BoxDecoration(color: s == activa ? Colors.white : null, borderRadius: BorderRadius.circular(8)),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (tablet) ...[Icon(s.icono, size: 18, color: color), const SizedBox(width: 8)],
                Text(s.titulo, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
              ]),
            ),
          ),
        ),
      );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: AppColors.kCardBorder, borderRadius: BorderRadius.circular(12)),
        child: Row(
          mainAxisSize: tablet ? MainAxisSize.min : MainAxisSize.max,
          children: [for (final s in secciones) tablet ? boton(s) : Expanded(child: boton(s))],
        ),
      ),
    );
  }
}
