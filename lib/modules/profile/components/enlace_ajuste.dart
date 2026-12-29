import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';

/// Una fila de Ajustes que lleva a otra página (equivale a EnlaceAjuste.jsx).
class EnlaceAjuste extends StatelessWidget {
  const EnlaceAjuste({super.key, required this.icono, required this.titulo, required this.texto, required this.onTap});

  final IconData icono;
  final String titulo;
  final String texto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.kCardBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          leading: Icon(icono, size: 20, color: AppColors.kBlue),
          minLeadingWidth: 20,
          title: Text(titulo,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.kTextPrimary)),
          subtitle: Text(texto, style: const TextStyle(fontSize: 12, color: AppColors.kTextSecondary)),
          trailing: const Icon(Icons.chevron_right, size: 16, color: AppColors.kTextMuted),
        ),
      );
}
