import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';

/// "Mesas" o "Mis mesas" (lo que ha atendido quien entra).
class PestanasMesero extends StatelessWidget {
  const PestanasMesero({super.key, required this.enMisMesas, required this.onElegir});

  final bool enMisMesas;
  final ValueChanged<bool> onElegir;

  @override
  Widget build(BuildContext context) => Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: AppColors.kCardBorder, borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              _pestana('Mesas', Icons.table_restaurant_outlined, activa: !enMisMesas, valor: false),
              _pestana('Mis mesas', Icons.assignment_outlined, activa: enMisMesas, valor: true),
            ]),
          ),
        ),
      );

  Widget _pestana(String texto, IconData icono, {required bool activa, required bool valor}) {
    final color = activa ? AppColors.kBlue : const Color(0xFF334155);
    return Expanded(
      child: Semantics(
        button: true,
        selected: activa,
        child: Material(
          color: activa ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: () => onElegir(valor),
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 42,
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(icono, size: 17, color: color),
                const SizedBox(width: 6),
                Text(texto, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
