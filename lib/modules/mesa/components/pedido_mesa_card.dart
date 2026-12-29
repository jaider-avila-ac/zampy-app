import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../../mesero/utils/estado_ronda.dart';
import '../../orders/components/boton_cancelar_pedido.dart';
import '../../orders/components/cuentas/item_ronda_fila.dart';
import '../../orders/models/cuenta_mesa.dart';
import '../../orders/utils/formato.dart';
import '../models/mesa_cliente.dart';
import 'pasos_pedido.dart';

/// Un pedido de la mesa: quién lo hizo, en qué va y qué lleva. Solo quien lo hizo puede cancelarlo, y por poco tiempo.
class PedidoMesaCard extends StatelessWidget {
  const PedidoMesaCard({
    super.key,
    required this.pedido,
    required this.admiteAdicion,
    required this.cancelando,
    required this.onAdicion,
    required this.onCancelar,
  });

  final PedidoMesa pedido;
  final bool Function(ItemRonda plato) admiteAdicion;
  final bool cancelando;
  final void Function(ItemRonda plato) onAdicion;
  final VoidCallback onCancelar;

  @override
  Widget build(BuildContext context) {
    final r = pedido.ronda;
    final estado = estadoRonda(r.estado);
    return Opacity(
      opacity: pedido.cancelado ? 0.6 : 1,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: pedido.mio ? 'Tú' : r.persona ?? 'Mesero',
                    children: [
                      TextSpan(
                          text: ' · ${hora(r.creadoEn)}',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: Color(0xFF64748B))),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.kTextPrimary),
                ),
              ),
              if (!r.abierta)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: estado.fondo, borderRadius: BorderRadius.circular(99)),
                  child: Text(estado.label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: estado.texto)),
                ),
            ]),
            if (r.abierta) ...[const SizedBox(height: 12), PasosPedido(estado: r.estado)],
            if (r.nota != null) ...[
              const SizedBox(height: 8),
              Text('Nota: ${r.nota}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
            ],
            const SizedBox(height: 4),
            for (final (i, item) in r.items.indexed) ...[
              if (i > 0) const Divider(height: 1, color: Color(0xFFF1F5F9)),
              ItemRondaFila(
                item: item,
                onAdicion: pedido.admiteAdiciones && admiteAdicion(item) ? () => onAdicion(item) : null,
              ),
            ],
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            const SizedBox(height: 8),
            Row(children: [
              const Expanded(child: Text('Total', style: _total)),
              Text(precio(r.total), style: _total),
            ]),
            BotonCancelarPedido(hasta: pedido.cancelableHasta, cancelando: cancelando, onPressed: onCancelar),
          ],
        ),
      ),
    );
  }

  static const _total = TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.kTextPrimary);
}
