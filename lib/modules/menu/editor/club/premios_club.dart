import 'package:flutter/material.dart';

import '../../../../shared/accion.dart';
import '../../../../shared/app_colors.dart';
import '../../../../shared/confirmar_dialog.dart';
import '../../../club/models/club.dart';
import '../../../orders/components/comun/hoja_formulario.dart';
import '../../../orders/utils/formato.dart';
import '../shared/seccion_tarjeta.dart';
import 'costo_premio.dart';
import 'premio_sheet.dart';
import 'use_club_menu.dart';

const _maximo = 5;
const _gris = TextStyle(fontSize: 14, color: AppColors.kTextSecondary);

/// Los premios del club: crear, cambiar y quitar.
class PremiosClub extends StatefulWidget {
  const PremiosClub({super.key, required this.ctrl});

  final UseClubMenu ctrl;

  @override
  State<PremiosClub> createState() => _PremiosClubState();
}

class _PremiosClubState extends State<PremiosClub> with Accion {
  void _abrir([Premio? premio]) => mostrarHoja(
      context,
      PremioSheet(menu: widget.ctrl.menu, premio: premio, pesosPorPunto: widget.ctrl.club!.pesosPorPunto, onGuardar: widget.ctrl.guardarPremio));

  Future<void> _eliminar(Premio p) async {
    final aviso = Confirmacion('¿Eliminar ${p.nombre}?', 'Tus clientes conservan sus puntos, pero ya no podrán pedir este premio.',
        'Eliminar',
        peligro: true);
    if (await confirmar(context, aviso) && mounted) await intentar(() => widget.ctrl.eliminarPremio(p.codigo));
  }

  @override
  Widget build(BuildContext context) {
    final club = widget.ctrl.club!;
    final premios = club.premios;
    final lleno = premios.length >= _maximo;
    return SeccionTarjeta(
      titulo: 'Premios',
      accion: lleno
          ? null
          : FilledButton.icon(
              onPressed: _abrir,
              style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 44), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Nuevo premio'),
            ),
      children: [
        const SizedBox(height: 8),
        Text(
          premios.isEmpty
              ? 'Empieza por aquí: crea lo que tus clientes pueden ganar, por ejemplo una gaseosa.'
              : 'El cliente solo puede pedirlos junto con una compra'
                  '${club.compraMinima > 0 ? ' desde ${precio(club.compraMinima)}' : ''}.',
          style: _gris,
        ),
        for (final (i, p) in premios.indexed) ...[
          if (i > 0) const Divider(height: 1, color: Color(0xFFF1F5F9)),
          _fila(p, club.pesosPorPunto),
        ],
        if (lleno) const Text('Tienes los $_maximo premios permitidos. Pocos y claros funcionan mejor.', style: _gris),
        avisoDeAccion(),
      ],
    );
  }

  Widget _fila(Premio p, int pesosPorPunto) {
    final costo = costoPremio(valor: p.valor, puntos: p.puntos, pesosPorPunto: pesosPorPunto);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        const Icon(Icons.card_giftcard, size: 22, color: AppColors.kBlue),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.nombre, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.kTextPrimary)),
            Text([textoPuntos(p.puntos), if (costo != null) 'te cuesta el ${porcentaje(costo.parte)}'].join(' · '),
                style: const TextStyle(fontSize: 12, color: AppColors.kTextSecondary)),
          ]),
        ),
        IconButton(
            onPressed: () => _abrir(p),
            tooltip: 'Cambiar ${p.nombre}',
            icon: const Icon(Icons.edit_outlined, size: 20, color: Color(0xFF64748B))),
        IconButton(
            onPressed: enviando ? null : () => _eliminar(p),
            tooltip: 'Eliminar ${p.nombre}',
            icon: const Icon(Icons.delete_outline, size: 20, color: Color(0xFF64748B))),
      ]),
    );
  }
}
