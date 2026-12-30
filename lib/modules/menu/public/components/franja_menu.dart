import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';
/// Franja encima del menú: para qué mesa se está pidiendo. [onVolver] null = sin flecha.
class FranjaMenu extends StatelessWidget {
  const FranjaMenu({super.key, required this.texto, required this.volver, this.onVolver});

  final String texto;
  final String volver; // lo que hace la flecha
  final VoidCallback? onVolver;

  @override
  Widget build(BuildContext context) => Container(
        color: AppColors.kBlue,
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(children: [
          if (onVolver != null)
            IconButton(
              onPressed: onVolver,
              tooltip: volver,
              icon: const Icon(Icons.arrow_back, size: 18, color: Color(0xFFE0E7FF)),
            )
          else
            const SizedBox(width: 12),
          Expanded(
            child: Text(texto,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
          ),
          const SizedBox(width: 12),
        ]),
      );
}
