import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';

/// Pocos números de un vistazo, en una sola franja (equivale a FranjaDatos.jsx).
class FranjaDatos extends StatelessWidget {
  const FranjaDatos({super.key, required this.datos});

  final List<({String titulo, String valor})> datos;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.kCardBorder),
        ),
        child: IntrinsicHeight(
          child: Row(children: [
            for (final (i, d) in datos.indexed) ...[
              if (i > 0) const VerticalDivider(width: 1, color: AppColors.kCardBorder),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(d.valor,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.kTextPrimary)),
                    ),
                    Text(d.titulo,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.kTextSecondary)),
                  ]),
                ),
              ),
            ],
          ]),
        ),
      );
}
