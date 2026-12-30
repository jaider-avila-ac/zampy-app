import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';
import '../../../../shared/responsive.dart';

/// El encabezado índigo: qué se hace aquí y, si puede usarla, la prueba gratis.
class CabeceraPlanes extends StatelessWidget {
  const CabeceraPlanes({
    super.key,
    required this.titulo,
    required this.texto,
    this.prueba,
    this.activando = false,
    required this.onPrueba,
  });

  final String titulo;
  final String texto;
  final String? prueba; // cuánto dura; null = no puede usarla
  final bool activando;
  final VoidCallback onPrueba;

  @override
  Widget build(BuildContext context) => Container(
        color: AppColors.kBlue,
        padding: contenidoPadding(context, maxWidth: 1040, horizontal: 20, top: 8, bottom: 72),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(titulo,
                style: const TextStyle(
                    fontSize: 32, height: 1.1, letterSpacing: -0.6, fontWeight: FontWeight.w900, color: Colors.white)),
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(texto, style: const TextStyle(fontSize: 15, height: 1.45, color: Color(0xFFE0E7FF))),
          ),
          if (prueba != null) ...[
            const SizedBox(height: 20),
            FilledButton(
              onPressed: activando ? null : onPrueba,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.kBlue,
                disabledBackgroundColor: const Color(0xFFE0E7FF),
                disabledForegroundColor: AppColors.kBlue,
                minimumSize: const Size(0, 50),
                padding: const EdgeInsets.symmetric(horizontal: 22),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(activando ? 'Publicando tu menú...' : 'Probar $prueba gratis',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 8),
            const Text('Sin tarjeta. Tu menú se publica de una vez.',
                style: TextStyle(fontSize: 13, color: Color(0xFFE0E7FF))),
          ],
        ]),
      );
}
