import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';
import '../../models/cuenta_mesa.dart';
import '../../utils/formato.dart';
import '../../utils/medios_pago.dart';

/// Lo que se le corrigió a una cuenta y lo que se ha pagado, con quién lo hizo. Nada si no hubo.
class MovimientosCuenta extends StatelessWidget {
  const MovimientosCuenta({super.key, required this.cuenta});

  final CuentaMesa cuenta;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (cuenta.ajustes.isNotEmpty)
            _Grupo('Correcciones', [
              for (final a in cuenta.ajustes)
                _Movimiento('${a.esCargo ? 'Cargo' : 'Descuento'} · ${a.motivo}', a.actor, suma: a.esCargo, valor: a.valor),
            ]),
          if (cuenta.pagos.isNotEmpty)
            _Grupo('Pagos', [
              for (final p in cuenta.pagos)
                _Movimiento('${p.esAbono ? 'Abono' : 'Reverso'} · ${mediosPago[p.medio] ?? p.medio}', p.actor, suma: p.esAbono, valor: p.valor),
            ]),
        ],
      );
}

class _Grupo extends StatelessWidget {
  const _Grupo(this.titulo, this.movimientos);

  final String titulo;
  final List<Widget> movimientos;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.only(top: 8),
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.kCardBorder))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(titulo, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF475569))),
            ...movimientos,
          ],
        ),
      );
}

class _Movimiento extends StatelessWidget {
  const _Movimiento(this.texto, this.autor, {required this.suma, required this.valor});

  final String texto;
  final String? autor;
  final bool suma;
  final num valor;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(texto, style: const TextStyle(fontSize: 13, color: Color(0xFF334155))),
                  if (autor != null) Text(autor!, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text('${suma ? '+' : '−'}${precio(valor)}',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: suma ? const Color(0xFF4338CA) : AppColors.kRed)),
          ],
        ),
      );
}
