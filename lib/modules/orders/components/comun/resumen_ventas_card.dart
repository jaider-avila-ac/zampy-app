import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';
import '../../models/pedido_negocio.dart';
import '../../utils/formato.dart';

/// Lo vendido en pedidos (domicilios) en el rango y, si el plan trae mesas y se vendió en ellas, el total de todo. El
/// detalle de las mesas está en "Cuentas" (equivale a ResumenVentas.jsx).
class ResumenVentasCard extends StatelessWidget {
  const ResumenVentasCard({super.key, required this.resumen, required this.conMesas});

  final ResumenVentas? resumen; // null mientras carga
  final bool conMesas;

  @override
  Widget build(BuildContext context) {
    const suave = TextStyle(fontSize: 14, color: Color(0xFFE0E7FF));
    final r = resumen;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(color: AppColors.kBlue, borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        const Icon(Icons.account_balance_wallet_outlined, size: 18, color: Color(0xFFE0E7FF)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Vendido en pedidos', style: suave),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(r == null ? '···' : precio(r.totalPedidos),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white)),
            ),
            if (conMesas && r != null && r.totalCuentas > 0)
              Text.rich(
                TextSpan(children: [
                  const TextSpan(text: 'Con lo vendido en mesas: '),
                  TextSpan(
                    text: precio(r.totalVentas),
                    style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                ]),
                style: suave,
              ),
          ]),
        ),
      ]),
    );
  }
}
