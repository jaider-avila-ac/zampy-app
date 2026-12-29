import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';

/// Una sección de una página de gestión: tarjeta blanca con su título y, a la derecha, su acción principal.
class SeccionTarjeta extends StatelessWidget {
  const SeccionTarjeta({super.key, this.titulo, this.accion, required this.children});

  final String? titulo;
  final Widget? accion;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.kCardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (titulo != null)
              Row(children: [
                Expanded(
                  child: Text(titulo!,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.kTextPrimary)),
                ),
                ?accion,
              ]),
            ...children,
          ],
        ),
      );
}
