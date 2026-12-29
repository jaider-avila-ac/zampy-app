import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';

const _pasos = [
  ('pendiente', 'Recibido', Icons.receipt_long_outlined),
  ('en_proceso', 'Preparando', Icons.soup_kitchen_outlined),
  ('listo', 'Listo', Icons.room_service_outlined),
  ('entregado', 'Entregado', Icons.check),
];

/// En qué va el pedido, paso a paso.
class PasosPedido extends StatelessWidget {
  const PasosPedido({super.key, required this.estado});

  final String estado;

  @override
  Widget build(BuildContext context) {
    final actual = _pasos.indexWhere((p) => p.$1 == estado);
    Widget linea(int i) => Expanded(
          child: Container(
            height: 2,
            color: i <= 0 || i >= _pasos.length
                ? Colors.transparent
                : i <= actual
                    ? AppColors.kBlue
                    : const Color(0xFFE2E8F0),
          ),
        );
    return Semantics(
      label: actual < 0 ? null : 'Pedido: ${_pasos[actual].$2}',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, (_, texto, icono)) in _pasos.indexed)
            Expanded(
              child: Column(children: [
                Row(children: [
                  linea(i),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i <= actual ? AppColors.kBlue : Colors.white,
                      border: Border.all(color: i <= actual ? AppColors.kBlue : const Color(0xFFCBD5E1)),
                    ),
                    child: Icon(icono, size: 17, color: i <= actual ? Colors.white : const Color(0xFF94A3B8)),
                  ),
                  linea(i + 1),
                ]),
                const SizedBox(height: 4),
                Text(texto,
                    maxLines: 1,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: i == actual ? FontWeight.w700 : FontWeight.w400,
                        color: i == actual ? AppColors.kTextPrimary : const Color(0xFF64748B))),
              ]),
            ),
        ],
      ),
    );
  }
}
