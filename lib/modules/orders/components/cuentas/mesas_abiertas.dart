import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';
import '../../models/cuenta_mesa.dart';
import '../../utils/formato.dart';

/// Cuánto va en las mesas que están abiertas ahora. Para verlas o cobrarlas se entra a Atender mesas.
class MesasAbiertas extends StatelessWidget {
  const MesasAbiertas({super.key, required this.cuentas, required this.onAtender});

  final List<CuentaMesa> cuentas;
  final VoidCallback onAtender;

  @override
  Widget build(BuildContext context) {
    final total = cuentas.fold<num>(0, (suma, c) => suma + c.valor);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: AppColors.kBlue, borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(cuentas.length == 1 ? '1 cuenta abierta ahora' : '${cuentas.length} cuentas abiertas ahora',
                  style: const TextStyle(fontSize: 14, color: Color(0xFFE0E7FF))),
              Text(precio(total), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white)),
            ],
          ),
        ),
        const SizedBox(width: 12),
        FilledButton.icon(
          onPressed: onAtender,
          style: FilledButton.styleFrom(
              backgroundColor: Colors.white, foregroundColor: AppColors.kBlue, minimumSize: const Size(0, 44), padding: const EdgeInsets.symmetric(horizontal: 14)),
          icon: const Icon(Icons.room_service_outlined, size: 18),
          label: const Text('Atender mesas'),
        ),
      ]),
    );
  }
}
