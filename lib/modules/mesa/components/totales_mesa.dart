import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../../orders/utils/formato.dart';
import '../models/mesa_cliente.dart';

/// Lo que vale la cuenta y lo que falta. Cada renglón sale solo si aporta algo.
class TotalesMesa extends StatelessWidget {
  const TotalesMesa({super.key, required this.cuenta});

  final CuentaCliente cuenta;

  @override
  Widget build(BuildContext context) {
    final pagado = cuenta.pagado != 0;
    Widget renglon(String nombre, num valor) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(children: [
            Expanded(child: Text(nombre, style: _gris)),
            Text(precio(valor), style: _gris),
          ]),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cuenta.mio != 0) renglon('Lo que pediste tú', cuenta.mio),
        if (cuenta.correccion != 0) renglon('Corrección del restaurante', cuenta.correccion),
        if (pagado) ...[renglon('Total de la mesa', cuenta.total), renglon('Pagado', cuenta.pagado)],
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Expanded(
            child: Text(pagado ? 'Falta por pagar' : 'Total de la mesa',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.kTextPrimary)),
          ),
          Text(precio(cuenta.saldo),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.kTextPrimary)),
        ]),
        const Text('El pago se hace con el mesero.', style: _gris),
      ],
    );
  }

  static const _gris = TextStyle(fontSize: 14, color: Color(0xFF475569));
}
