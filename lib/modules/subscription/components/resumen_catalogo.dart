import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../utils/cupo_plan.dart';

// Equivalente a src/modules/subscription/components/ResumenCatalogo.jsx en React.

/// Mientras el menú no tiene plan: cuánto lleva de su espacio y qué plan le sirve. Con suscripción no se muestra.
class ResumenCatalogo extends StatelessWidget {
  const ResumenCatalogo({super.key, required this.productos, required this.categorias, required this.limites});

  final int productos;
  final int categorias;
  final LimitesPlan limites;

  @override
  Widget build(BuildContext context) {
    final prueba = limites.prueba;
    if (prueba == null) return const SizedBox.shrink();
    const fuerte = TextStyle(fontWeight: FontWeight.w700, color: AppColors.kTextPrimary);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.kCardBorder),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text.rich(
        TextSpan(
          style: const TextStyle(fontSize: 12, height: 1.4, color: AppColors.kTextSecondary),
          children: [
            const TextSpan(text: 'Llevas '),
            TextSpan(text: '$productos de ${limites.productos.total}', style: fuerte),
            const TextSpan(text: ' productos y '),
            TextSpan(text: '$categorias de ${limites.categorias.total}', style: fuerte),
            const TextSpan(text: ' categorías.'),
            if (limites.planRecomendado case final plan?) ...[
              const TextSpan(text: '\nRecomendado para lo que llevas: '),
              TextSpan(text: '$plan.', style: fuerte),
            ],
            if (prueba.activada) TextSpan(text: '\nPrueba gratis activada: tus ${prueba.dias} días empiezan cuando publiques.'),
          ],
        ),
      ),
    );
  }
}
