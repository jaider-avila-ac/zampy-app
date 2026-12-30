import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../utils/cupo_plan.dart';

// Equivalente a src/modules/subscription/components/AvisoCupo.jsx en React.

/// El plan no admite más productos o categorías. onAccion: a dónde lleva el botón (null = sin botón).
class AvisoCupo extends StatelessWidget {
  const AvisoCupo({
    super.key,
    required this.aviso,
    this.texto = 'Actualizar plan',
    this.onAccion,
    this.cargando = false,
  });

  final AvisoDeCupo aviso;
  final String texto;
  final VoidCallback? onAccion;
  final bool cargando;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.kBlue, borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(aviso.titulo, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
            const SizedBox(height: 2),
            Text(aviso.detalle, style: const TextStyle(fontSize: 12, color: Color(0xFFE0E7FF))),
            if (onAccion != null) ...[
              const SizedBox(height: 10),
              FilledButton(
                onPressed: cargando ? null : onAccion,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.kBlue,
                  disabledBackgroundColor: const Color(0xFFE0E7FF),
                ),
                child: Text(texto, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              ),
            ],
          ],
        ),
      );
}
