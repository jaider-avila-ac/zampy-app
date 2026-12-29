import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';
import '../../models/cuenta_mesa.dart';
import '../../utils/formato.dart';

/// Un producto del pedido con sus opciones, nota y precio. [onAdicion]: solo si a ese plato se le puede agregar algo.
class ItemRondaFila extends StatelessWidget {
  const ItemRondaFila({super.key, required this.item, this.onAdicion});

  final ItemRonda item;
  final VoidCallback? onAdicion;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text('${item.cantidad} × ${item.adicionDe == null ? item.nombre : 'Adición para ${item.nombre}'}',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.kTextPrimary)),
                ),
                const SizedBox(width: 12),
                Text(precio(item.precioUnit * item.cantidad), style: const TextStyle(fontSize: 14, color: Color(0xFF334155))),
              ],
            ),
            if (item.detalle != null) Text(item.detalle!, style: const TextStyle(fontSize: 14, color: Color(0xFF64748B))),
            if (item.nota != null)
              Text('Nota: ${item.nota}',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
            if (onAdicion != null)
              TextButton.icon(
                onPressed: onAdicion,
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  foregroundColor: AppColors.kBlue,
                  textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Agregar adición'),
              ),
          ],
        ),
      );
}
