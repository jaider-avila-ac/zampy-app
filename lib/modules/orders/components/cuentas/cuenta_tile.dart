import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';
import '../../../club/components/qr_puntos_sheet.dart';
import '../../models/cuenta_mesa.dart';
import '../../utils/formato.dart';
import 'detalle_cuenta.dart';

/// Una cuenta de mesa cerrada: al tocarla se despliega lo que se pidió y, si algo quedó mal, cómo corregirlo.
class CuentaTile extends StatefulWidget {
  const CuentaTile({super.key, required this.menu, required this.cuenta, required this.onCorregir, required this.onPago});

  final String menu;
  final CuentaMesa cuenta;
  final VoidCallback onCorregir;
  final VoidCallback onPago;

  @override
  State<CuentaTile> createState() => _CuentaTileState();
}

class _CuentaTileState extends State<CuentaTile> {
  bool _abierta = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.cuenta;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () => setState(() => _abierta = !_abierta),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(children: [
              const Icon(Icons.receipt_outlined, size: 18, color: Color(0xFF94A3B8)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.referencia == null ? c.mesaNombre : '${c.mesaNombre} · ${c.referencia}',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.kTextPrimary)),
                    Text(['Mesero: ${c.meseroNombre ?? '—'}', hora(c.cerradaEn)].join(' · '),
                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(precio(c.total), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
              Icon(_abierta ? Icons.expand_more : Icons.chevron_right, size: 20, color: const Color(0xFF94A3B8)),
            ]),
          ),
        ),
        if (_abierta)
          Container(
            color: const Color(0xFFF8FAFC),
            padding: const EdgeInsets.fromLTRB(20, 4, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DetalleCuenta(cuenta: c),
                const SizedBox(height: 4),
                BotonQrPuntos(menu: widget.menu, cuenta: c),
                Wrap(spacing: 8, children: [
                  _Accion(Icons.price_change_outlined, 'Corregir valor', widget.onCorregir),
                  if (c.saldoPendiente != 0)
                    _Accion(Icons.account_balance_wallet_outlined, 'Conciliar saldo', widget.onPago),
                ]),
              ],
            ),
          ),
      ],
    );
  }
}

class _Accion extends StatelessWidget {
  const _Accion(this.icono, this.texto, this.onTap);

  final IconData icono;
  final String texto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton.icon(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.kBlue,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        icon: Icon(icono, size: 18),
        label: Text(texto),
      );
}
