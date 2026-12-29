import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../shared/app_colors.dart';
import '../../../club/models/club.dart' show textoPuntos;
import '../../../orders/components/comun/hoja_formulario.dart';
import '../shared/seccion_tarjeta.dart';
import 'cliente_club.dart';
import 'compras_cliente_sheet.dart';
import 'use_club_menu.dart';

enum _Vista {
  todos('Los que más compran', 'Todavía nadie se ha unido. Tus clientes ven el club en tu menú y al terminar un pedido.'),
  ausentes('Dejaron de venir', 'Nadie lleva más de 30 días sin comprar.');

  const _Vista(this.titulo, this.vacio);
  final String titulo;
  final String vacio;
}

/// Quiénes están en el club: los más fieles primero, o los que llevan un mes sin comprar.
class ClientesClub extends StatefulWidget {
  const ClientesClub({super.key, required this.ctrl, required this.negocio});

  final UseClubMenu ctrl;
  final String negocio;

  @override
  State<ClientesClub> createState() => _ClientesClubState();
}

class _ClientesClubState extends State<ClientesClub> {
  _Vista _vista = _Vista.todos;

  @override
  Widget build(BuildContext context) {
    final todos = widget.ctrl.clientes;
    final lista = _vista == _Vista.todos ? todos : todos.where((c) => c.seFue()).toList();
    return SeccionTarjeta(
      titulo: 'Tus clientes (${todos.length})',
      children: [
        const SizedBox(height: 12),
        SegmentedButton<_Vista>(
          segments: [
            for (final v in _Vista.values)
              ButtonSegment(value: v, label: FittedBox(fit: BoxFit.scaleDown, child: Text(v.titulo))),
          ],
          selected: {_vista},
          showSelectedIcon: false,
          onSelectionChanged: (s) => setState(() => _vista = s.first),
        ),
        if (lista.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(_vista.vacio,
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: AppColors.kTextSecondary)),
          )
        else
          for (final (i, c) in lista.indexed) ...[
            if (i > 0) const Divider(height: 1, color: Color(0xFFF1F5F9)),
            ClienteFila(
              cliente: c,
              negocio: widget.negocio,
              onVerCompras: () => abrirHoja<void>(
                  context, ComprasClienteSheet(menu: widget.ctrl.menu, cliente: c, onAnulado: widget.ctrl.recargarClientes)),
            ),
          ],
      ],
    );
  }
}

/// Un cliente del club. Solo se le puede escribir si aceptó recibir promociones.
class ClienteFila extends StatelessWidget {
  const ClienteFila({super.key, required this.cliente, required this.negocio, required this.onVerCompras});

  final ClienteClub cliente;
  final String negocio;
  final VoidCallback onVerCompras;

  @override
  Widget build(BuildContext context) {
    final whatsapp = cliente.whatsapp(negocio);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(cliente.nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.kTextPrimary)),
              Text(cliente.resumen(), style: const TextStyle(fontSize: 12, color: AppColors.kTextSecondary)),
              Text(textoPuntos(cliente.puntos),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.kBlue)),
              if (cliente.compras > 0)
                TextButton(
                  onPressed: onVerCompras,
                  style: TextButton.styleFrom(
                      minimumSize: const Size(0, 40), padding: EdgeInsets.zero, foregroundColor: const Color(0xFF334155)),
                  child: const Text('Ver compras',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, decoration: TextDecoration.underline)),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        if (whatsapp != null)
          OutlinedButton.icon(
            onPressed: () => launchUrl(whatsapp, mode: LaunchMode.externalApplication),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 44),
              foregroundColor: const Color(0xFF334155),
              side: const BorderSide(color: Color(0xFFCBD5E1)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            icon: const Icon(Icons.chat_outlined, size: 18),
            label: const Text('Escribirle'),
          )
        else
          Text(cliente.aceptaPromos ? 'Sin número' : 'No aceptó mensajes',
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
      ]),
    );
  }
}
