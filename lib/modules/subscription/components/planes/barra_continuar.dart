import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';
import '../../../../shared/responsive.dart';
import '../../utils/plan_vista.dart';

/// Siempre a la vista: qué plan lleva elegido, cuánto cuesta y seguir al pago.
class BarraContinuar extends StatelessWidget {
  const BarraContinuar({super.key, required this.plan, required this.texto, required this.onContinuar});

  final PlanVista plan;
  final String texto;
  final VoidCallback onContinuar;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        elevation: 12,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: contenidoPadding(context, maxWidth: 1040, horizontal: 20, top: 12, bottom: 12),
            child: Row(children: [
              Expanded(
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(plan.nombre,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.kTextPrimary)),
                  if (plan.precio != null)
                    Text('${plan.precio} al mes', style: const TextStyle(fontSize: 13, color: AppColors.kTextSecondary)),
                ]),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: onContinuar,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 52),
                  padding: const EdgeInsets.symmetric(horizontal: 26),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(texto, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ),
            ]),
          ),
        ),
      );
}
