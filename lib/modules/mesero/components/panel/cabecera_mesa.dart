import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';
import '../../../../shared/menu_acciones.dart';
import '../../../orders/models/cuenta_mesa.dart';
import '../../../orders/utils/formato.dart';

/// Nombre de la mesa, lo que vale la cuenta y, en "⋯", lo que se usa poco. Si se dividió, una pestaña por cuenta.
class CabeceraMesa extends StatelessWidget {
  const CabeceraMesa({
    super.key,
    required this.mesaNombre,
    required this.cuentas,
    required this.activa,
    this.onVolver,
    required this.onElegirCuenta,
    required this.onSeparar,
    required this.onCorregir,
    required this.onCancelar,
  });

  final String mesaNombre;
  final List<CuentaMesa> cuentas;
  final CuentaMesa? activa;
  final VoidCallback? onVolver; // null: las mesas ya se ven al lado
  final ValueChanged<String> onElegirCuenta;
  final VoidCallback onSeparar;
  final VoidCallback onCorregir;
  final VoidCallback onCancelar;

  @override
  Widget build(BuildContext context) {
    final c = activa;
    return Container(
      padding: EdgeInsets.fromLTRB(onVolver == null ? 16 : 4, 6, 4, 10),
      decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: AppColors.kCardBorder))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            if (onVolver != null)
              IconButton(tooltip: 'Volver a las mesas', onPressed: onVolver, icon: const Icon(Icons.arrow_back, size: 22)),
            Expanded(
              child: Text(mesaNombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.kTextPrimary)),
            ),
            if (c != null) ...[
              const SizedBox(width: 8),
              Text(precio(c.valor),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.kTextPrimary)),
              MenuAcciones(etiqueta: 'Más opciones de la cuenta', acciones: [
                AccionMenu(Icons.call_split, 'Abrir cuenta aparte', onSeparar),
                AccionMenu(Icons.price_change_outlined, 'Corregir valor', onCorregir),
                AccionMenu(Icons.cancel_outlined, 'Cancelar cuenta', onCancelar,
                    peligro: true,
                    motivo: c.rondas.any((r) => r.estado == 'entregado') ? 'Ya se entregaron platos' : null),
              ]),
            ] else
              const SizedBox(height: 48),
          ]),
          if (c != null && c.totalPagado > 0)
            Padding(
              padding: const EdgeInsets.only(right: 12, left: 12),
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(text: 'Pagado ${precio(c.totalPagado)} · ${c.falta < 0 ? 'devolver' : 'falta'} '),
                  TextSpan(
                      text: precio(c.falta.abs()),
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.kTextPrimary)),
                ]),
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 14, color: Color(0xFF475569)),
              ),
            ),
          if (cuentas.length > 1)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.only(left: onVolver == null ? 0 : 12, right: 12, top: 4),
              child: Row(children: [
                for (final cuenta in cuentas)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _PestanaCuenta(
                      texto: cuenta.referencia ?? 'Principal',
                      activa: cuenta.codigo == c?.codigo,
                      onTap: () => onElegirCuenta(cuenta.codigo),
                    ),
                  ),
              ]),
            ),
        ],
      ),
    );
  }
}

class _PestanaCuenta extends StatelessWidget {
  const _PestanaCuenta({required this.texto, required this.activa, required this.onTap});

  final String texto;
  final bool activa;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
        label: Text(texto),
        selected: activa,
        showCheckmark: false,
        onSelected: (_) => onTap(),
        labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: activa ? Colors.white : const Color(0xFF334155)),
        selectedColor: AppColors.kBlue,
        backgroundColor: Colors.white,
        shape: StadiumBorder(side: BorderSide(color: activa ? AppColors.kBlue : const Color(0xFFCBD5E1))),
      );
}
