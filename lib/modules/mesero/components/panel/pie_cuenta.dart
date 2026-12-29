import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';
import '../../../club/components/qr_puntos_sheet.dart';
import '../../../orders/models/cuenta_mesa.dart';

/// Lo que sigue en la mesa: agregar algo y, cuando ya se entregó todo, registrar el pago o cerrar. Solo un botón
/// principal a la vez.
class PieCuenta extends StatelessWidget {
  const PieCuenta({
    super.key,
    required this.menu,
    required this.cuenta,
    required this.cerrando,
    required this.onDelMenu,
    required this.onFueraDelMenu,
    required this.onPago,
    required this.onCerrar,
  });

  final String menu;
  final CuentaMesa? cuenta;
  final bool cerrando;
  final VoidCallback onDelMenu;
  final VoidCallback onFueraDelMenu;
  final VoidCallback onPago;
  final VoidCallback onCerrar;

  static final _forma = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  static const _alto = Size.fromHeight(48);

  @override
  Widget build(BuildContext context) {
    final c = cuenta;
    final terminar = c != null && !c.rondas.any((r) => r.abierta);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.kCardBorder))),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (c?.qrDePuntos ?? false) BotonQrPuntos(menu: menu, cuenta: c),
          Row(spacing: 8, children: [
            Expanded(child: _boton(Icons.add, c == null ? 'Tomar pedido' : 'Agregar', onDelMenu, principal: !terminar)),
            Expanded(child: _boton(Icons.edit_note, 'Fuera del menú', onFueraDelMenu, principal: false)),
          ]),
          if (terminar)
            c.saldoPendiente != 0
                ? _boton(Icons.account_balance_wallet_outlined,
                    c.saldoPendiente > 0 ? 'Registrar pago' : 'Registrar devolución', onPago)
                : _boton(Icons.receipt_long_outlined, cerrando ? 'Cerrando…' : 'Cerrar cuenta', cerrando ? null : onCerrar),
        ],
      ),
    );
  }

  Widget _boton(IconData icono, String texto, VoidCallback? onTap, {bool principal = true}) {
    final etiqueta = FittedBox(fit: BoxFit.scaleDown, child: Text(texto));
    const relleno = EdgeInsets.symmetric(horizontal: 10);
    return principal
        ? FilledButton.icon(
            onPressed: onTap,
            style: FilledButton.styleFrom(minimumSize: _alto, shape: _forma, padding: relleno),
            icon: Icon(icono, size: 18),
            label: etiqueta,
          )
        : OutlinedButton.icon(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              minimumSize: _alto,
              shape: _forma,
              padding: relleno,
              foregroundColor: AppColors.kTextPrimary,
              side: const BorderSide(color: Color(0xFFCBD5E1)),
            ),
            icon: Icon(icono, size: 18),
            label: etiqueta,
          );
  }
}
