import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../../orders/utils/formato.dart';
import '../models/pedido_cocina.dart';

/// Un plato por preparar, para leerlo de lejos: cuántos, qué lleva y lo que anotaron.
class ItemCocinaFila extends StatelessWidget {
  const ItemCocinaFila({super.key, required this.item});

  final ItemCocina item;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(children: [
                      TextSpan(text: '${item.cantidad} × ', style: const TextStyle(color: AppColors.kBlue)),
                      TextSpan(text: item.adicion ? 'Adición para ${item.nombre}' : item.nombre),
                    ]),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 1.3, color: AppColors.kTextPrimary),
                  ),
                ),
                const SizedBox(width: 12),
                Text(precio(item.precioUnit * item.cantidad),
                    style: const TextStyle(fontSize: 14, color: AppColors.kTextSecondary)),
              ],
            ),
            for (final o in item.opciones) _OpcionFila(o),
            if (item.nota != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text('Nota: ${item.nota}',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.kTextPrimary)),
              ),
          ],
        ),
      );
}

/// Una opción en su propia línea. Lo que hay que quitar va en rojo: es lo que más se pasa por alto.
class _OpcionFila extends StatelessWidget {
  const _OpcionFila(this.opcion);

  final OpcionCocina opcion;

  @override
  Widget build(BuildContext context) {
    // lo que trae el servidor → cómo se lee de lejos; lo demás son grupos y llevan el nombre que les puso el dueño
    final titulo = switch (opcion.titulo) {
      'Tamaño' => null,
      'Sin' => 'SIN',
      'Adiciones' => 'CON',
      final t => t,
    };
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Text.rich(
        TextSpan(children: [
          if (titulo != null)
            TextSpan(
              text: '$titulo ',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: opcion.titulo == 'Sin' ? AppColors.kRed : AppColors.kTextPrimary,
              ),
            ),
          TextSpan(text: opcion.valor),
        ]),
        style: const TextStyle(fontSize: 14, color: Color(0xFF334155)),
      ),
    );
  }
}
