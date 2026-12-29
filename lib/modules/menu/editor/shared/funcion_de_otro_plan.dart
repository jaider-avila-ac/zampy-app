import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/app_colors.dart';

/// Lo que se ve al abrir algo que el plan del menú no incluye (equivale a FuncionDeOtroPlan.jsx).
class FuncionDeOtroPlan extends StatelessWidget {
  const FuncionDeOtroPlan({super.key, required this.codigo, required this.icono, required this.titulo, required this.descripcion});

  final String codigo;
  final IconData icono;
  final String titulo;
  final String descripcion;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(icono, size: 36, color: AppColors.kBlue),
              const SizedBox(height: 12),
              Text(titulo, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.kTextPrimary)),
              const SizedBox(height: 8),
              Text(
                  '$descripcion Viene en los planes Avanzado y Premium. Si ya tienes un plan activo, puedes cambiarlo cuando termine tu periodo.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, height: 1.4, color: AppColors.kTextSecondary)),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => context.go('/menus/$codigo/edit?tab=publish'),
                style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 46), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: const Text('Ver mi plan'),
              ),
            ]),
          ),
        ),
      );
}
