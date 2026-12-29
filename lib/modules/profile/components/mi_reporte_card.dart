import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../models/mi_reporte.dart';

class MiReporteCard extends StatelessWidget {
  const MiReporteCard({super.key, required this.reporte});

  final MiReporte reporte;

  @override
  Widget build(BuildContext context) {
    final r = reporte;
    const gris = TextStyle(fontSize: 12, color: AppColors.kTextSecondary);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.kCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(r.resultado,
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w700, color: r.pendiente ? AppColors.kTextSecondary : AppColors.kBlue)),
          Text('${r.resena == null ? 'Menú' : 'Reseña en'} ${r.menu}',
              style: const TextStyle(fontSize: 14, color: AppColors.kTextPrimary)),
          if (r.resena != null)
            Container(
              padding: const EdgeInsets.only(left: 10),
              decoration: const BoxDecoration(border: Border(left: BorderSide(color: AppColors.kCardBorder, width: 2))),
              child: Text(r.resena!, style: const TextStyle(fontSize: 14, color: AppColors.kTextSecondary)),
            ),
          Text('${r.motivo} · ${r.fecha}', style: gris),
        ],
      ),
    );
  }
}
