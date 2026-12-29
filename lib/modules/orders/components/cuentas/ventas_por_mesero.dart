import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';
import '../../models/cuenta_mesa.dart';
import '../../utils/formato.dart';
import '../comun/estados_lista.dart';

/// Cuánto vendió cada mesero en el rango. Con uno solo no se muestra: sería repetir el total.
class VentasPorMesero extends StatelessWidget {
  const VentasPorMesero({super.key, required this.ventas});

  final List<VentaMesero> ventas;

  @override
  Widget build(BuildContext context) {
    if (ventas.length < 2) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TarjetaLista(children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Ventas por mesero',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.kTextPrimary)),
          ),
        ),
        for (final v in ventas) ...[
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            child: Row(children: [
              Expanded(child: Text(v.nombre, style: const TextStyle(fontSize: 14, color: Color(0xFF334155)))),
              Text(precio(v.total), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            ]),
          ),
        ],
      ]),
    );
  }
}
