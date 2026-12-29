import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';
import '../../../../shared/menu_acciones.dart';
import '../../../orders/components/cuentas/item_ronda_fila.dart';
import '../../../orders/models/cuenta_mesa.dart';
import '../../../orders/utils/formato.dart';
import '../../utils/estado_ronda.dart';

/// Un pedido de la mesa: quién lo hizo, qué lleva y el botón para entregarlo; lo menos usado va en "⋯".
class RondaCard extends StatelessWidget {
  const RondaCard({
    super.key,
    required this.ronda,
    required this.actualizando,
    required this.admiteAdicion,
    required this.onCambiarEstado,
    required this.onCancelar,
    required this.onAdicion,
  });

  final RondaCuenta ronda;
  final String? actualizando; // código del pedido que está cambiando (deshabilita todos)
  final bool Function(ItemRonda) admiteAdicion;
  final ValueChanged<String> onCambiarEstado;
  final VoidCallback onCancelar;
  final ValueChanged<ItemRonda> onAdicion;

  @override
  Widget build(BuildContext context) {
    final cancelada = ronda.estado == 'cancelado';
    final listo = ronda.estado == 'listo';
    return Opacity(
      opacity: cancelada ? 0.6 : 1,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: listo ? AppColors.kBlue : AppColors.kCardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _encabezado(),
            if (ronda.nota != null)
              Container(
                margin: const EdgeInsets.only(top: 4, bottom: 4),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8)),
                child: Text('Nota: ${ronda.nota}',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.kTextPrimary)),
              ),
            for (final (i, item) in ronda.items.indexed) ...[
              if (i > 0) const Divider(height: 1, color: Color(0xFFF1F5F9)),
              ItemRondaFila(item: item, onAdicion: !cancelada && admiteAdicion(item) ? () => onAdicion(item) : null),
            ],
            // con un solo plato el total sería repetir su precio
            if (ronda.items.length != 1) _total(),
            if (ronda.abierta) _entregar(principal: listo),
          ],
        ),
      ),
    );
  }

  Widget _encabezado() {
    final e = estadoRonda(ronda.estado);
    return Row(children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: e.fondo, borderRadius: BorderRadius.circular(20)),
        child: Text(e.label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: e.texto)),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text([?ronda.persona, hora(ronda.creadoEn)].join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, color: Color(0xFF64748B))),
      ),
      if (ronda.abierta)
        MenuAcciones(etiqueta: 'Más opciones del pedido', acciones: [
          if (ronda.estado == 'pendiente')
            AccionMenu(Icons.soup_kitchen_outlined, 'Marcar en preparación', () => onCambiarEstado('en_proceso')),
          AccionMenu(Icons.cancel_outlined, 'Cancelar pedido', onCancelar, peligro: true),
        ])
      else
        const SizedBox(height: 40),
    ]);
  }

  Widget _total() {
    const estilo = TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.kTextPrimary);
    return Container(
      padding: const EdgeInsets.only(top: 8),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.kCardBorder))),
      child: Row(children: [const Expanded(child: Text('Total', style: estilo)), Text(precio(ronda.total), style: estilo)]),
    );
  }

  Widget _entregar({required bool principal}) {
    final onTap = actualizando != null ? null : () => onCambiarEstado('entregado');
    final forma = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
    const alto = Size.fromHeight(44);
    final texto = Text(actualizando == ronda.codigo ? 'Guardando…' : 'Marcar entregado');
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: principal
          ? FilledButton(onPressed: onTap, style: FilledButton.styleFrom(minimumSize: alto, shape: forma), child: texto)
          : OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                minimumSize: alto,
                shape: forma,
                foregroundColor: AppColors.kTextPrimary,
                side: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
              child: texto,
            ),
    );
  }
}
