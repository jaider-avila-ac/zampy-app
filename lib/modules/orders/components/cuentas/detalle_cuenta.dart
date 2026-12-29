import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';
import '../../models/cuenta_mesa.dart';
import '../../utils/estado_pedido.dart';
import '../../utils/formato.dart';
import 'movimientos_cuenta.dart';

/// Lo que tuvo una cuenta cerrada: lo pedido con sus notas, las correcciones, los pagos y el saldo si quedó alguno.
class DetalleCuenta extends StatelessWidget {
  const DetalleCuenta({super.key, required this.cuenta});

  final CuentaMesa cuenta;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // con una sola ronda su valor es el de la cuenta, que ya se ve arriba
          for (final r in cuenta.rondas) _Ronda(r, conTotal: cuenta.rondas.length > 1),
          MovimientosCuenta(cuenta: cuenta),
          if (cuenta.saldoPendiente != 0)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.only(top: 6),
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.kCardBorder))),
              child: Row(children: [
                const Expanded(child: Text('Saldo pendiente', style: _fuerte)),
                Text(precio(cuenta.saldoPendiente), style: _fuerte),
              ]),
            ),
        ],
      );
}

const _fuerte = TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.kTextPrimary);
const _normal = TextStyle(fontSize: 13, color: Color(0xFF334155));

class _Ronda extends StatelessWidget {
  const _Ronda(this.ronda, {required this.conTotal});

  final RondaCuenta ronda;
  final bool conTotal;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Expanded(
                child: Text(estadosPedido[ronda.estado]?.label ?? ronda.estado,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF475569))),
              ),
              if (conTotal) Text(precio(ronda.total), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ]),
            if (ronda.nota != null) Text('Nota: ${ronda.nota}', style: _fuerte),
            for (final item in ronda.items)
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.only(left: 10),
                decoration: const BoxDecoration(border: Border(left: BorderSide(color: AppColors.kCardBorder, width: 2))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${item.cantidad} × ${item.nombre}', style: _normal),
                    if (item.detalle != null)
                      Text(item.detalle!, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                    if (item.nota != null) Text('Nota: ${item.nota}', style: _fuerte),
                  ],
                ),
              ),
          ],
        ),
      );
}
