import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';

/// Un ajuste que se prende o se apaga, con su explicación. [onCambiar] null: ocupado.
class AjusteInterruptor extends StatelessWidget {
  const AjusteInterruptor({
    super.key,
    required this.icono,
    required this.titulo,
    required this.explicacion,
    required this.encendido,
    required this.onCambiar,
  });

  final IconData icono;
  final String titulo;
  final String explicacion;
  final bool encendido;
  final ValueChanged<bool>? onCambiar;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.kCardBorder),
        ),
        child: Row(children: [
          Icon(icono, size: 20, color: AppColors.kBlue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(titulo, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.kTextPrimary)),
              Text(explicacion, style: const TextStyle(fontSize: 11, color: AppColors.kTextMuted)),
            ]),
          ),
          Switch(
            value: encendido,
            onChanged: onCambiar,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.kBlue,
          ),
        ]),
      );
}
