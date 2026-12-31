import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../utils/plan_vista.dart';
import 'planes/tarjeta_plan.dart';

/// Lo que se va a pagar: la tarjeta del plan (la misma con la que se elige) y el valor que cobra Google Play.
class ResumenDelPago extends StatelessWidget {
  const ResumenDelPago({super.key, required this.plan, required this.resumen, required this.precio, this.tipo});

  /// Null si no cargaron los datos del plan: el valor se muestra igual.
  final PlanVista? plan;
  final String resumen;
  final String precio;
  final String? tipo; // checkout | renovacion | upgrade

  static const _sellos = {'checkout': 'Tu suscripción', 'renovacion': 'Renovación', 'upgrade': 'Cambio de plan'};

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (plan != null) ...[
          LayoutBuilder(
            builder: (_, caja) => TarjetaPlan(
              plan: plan!, resumen: resumen, ancho: caja.maxWidth, elegido: true, abierta: false, sello: _sellos[tipo],
            ),
          ),
          const SizedBox(height: 20),
        ],
        const Text('Hoy se te cobra', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.kTextSecondary)),
        Text(precio,
            style: const TextStyle(fontSize: 28, letterSpacing: -0.5, fontWeight: FontWeight.w900, color: AppColors.kTextPrimary)),
        const SizedBox(height: 4),
        const Text(
          'Si renuevas a tiempo conservas tu precio en dólares; el valor en tu moneda depende del dólar de ese día.',
          style: TextStyle(fontSize: 14, height: 1.45, color: AppColors.kTextSecondary),
        ),
      ]);
}
