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

  static Widget _plan(String nombre) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(border: Border.all(color: AppColors.kBlue, width: 1.5), borderRadius: BorderRadius.circular(99)),
        child: Text(nombre, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.kBlue)),
      );

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Material(
              color: Colors.white,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: const BorderSide(color: AppColors.kCardBorder),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Container(
                  height: 128,
                  color: AppColors.kBlue,
                  alignment: Alignment.center,
                  child: Icon(icono, size: 60, color: Colors.white),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(titulo,
                        style: const TextStyle(fontSize: 22, height: 1.2, fontWeight: FontWeight.w900, color: AppColors.kTextPrimary)),
                    const SizedBox(height: 8),
                    Text(descripcion, style: const TextStyle(fontSize: 15, height: 1.45, color: AppColors.kTextSecondary)),
                    const SizedBox(height: 18),
                    Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      const Text('Viene en', style: TextStyle(fontSize: 13, color: AppColors.kTextSecondary)),
                      _plan('Avanzado'),
                      _plan('Premium'),
                    ]),
                    const SizedBox(height: 22),
                    FilledButton(
                      onPressed: () => context.go('/menus/$codigo/edit?tab=publish'),
                      style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                      child: const Text('Ver mi plan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(height: 12),
                    const Text('Si ya tienes un plan activo, puedes cambiarlo cuando termine tu periodo.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, height: 1.4, color: AppColors.kTextSecondary)),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      );
}
