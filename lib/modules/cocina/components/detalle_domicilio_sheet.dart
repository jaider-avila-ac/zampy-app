import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../shared/app_colors.dart';
import '../../orders/components/comun/hoja_formulario.dart';
import '../hooks/use_gestion_domicilios.dart';
import '../hooks/use_tablero_cocina.dart';
import '../models/pedido_cocina.dart';

/// A dónde va un domicilio del tablero, quién lo lleva y cómo termina. Lo ven el dueño y los editores. Si el pedido ya
/// salió de la cocina (lo entregó o canceló alguien más), se cierra sola.
class DetalleDomicilioSheet extends StatefulWidget {
  const DetalleDomicilioSheet({
    super.key,
    required this.codigo,
    required this.tablero,
    required this.gestion,
    required this.onTerminar,
  });

  final String codigo;
  final UseTableroCocina tablero;
  final UseGestionDomicilios gestion;
  final void Function(PedidoCocina pedido, String estado) onTerminar;

  @override
  State<DetalleDomicilioSheet> createState() => _DetalleDomicilioSheetState();
}

class _DetalleDomicilioSheetState extends State<DetalleDomicilioSheet> {
  PedidoCocina? get _pedido => widget.tablero.pedidos?.where((p) => p.codigo == widget.codigo).firstOrNull;
  late PedidoCocina _ultimo = _pedido!;

  @override
  void initState() {
    super.initState();
    widget.tablero.addListener(_alCambiar);
    widget.gestion.addListener(_alCambiar);
  }

  @override
  void dispose() {
    widget.tablero.removeListener(_alCambiar);
    widget.gestion.removeListener(_alCambiar);
    super.dispose();
  }

  void _alCambiar() {
    if (!mounted) return;
    final actual = _pedido;
    if (actual != null) {
      setState(() => _ultimo = actual);
      return;
    }
    // también cierra la confirmación, si estaba abierta encima
    final ruta = ModalRoute.of(context);
    if (ruta == null || !ruta.isActive) return;
    Navigator.of(context)
      ..popUntil((r) => r == ruta)
      ..pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = _ultimo;
    final g = widget.gestion;
    final entrega = p.entrega ?? const EntregaCocina();
    final actual = g.repartidores.any((r) => r.codigo == entrega.repartidorCodigo) ? entrega.repartidorCodigo : null;

    return HojaFormulario(titulo: p.persona ?? 'Domicilio', children: [
      if (entrega.direccion != null)
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.place_outlined, size: 20, color: AppColors.kBlue),
          const SizedBox(width: 8),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(entrega.direccion!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              if (entrega.referencia != null)
                Text(entrega.referencia!, style: const TextStyle(fontSize: 14, color: AppColors.kTextSecondary)),
            ]),
          ),
        ]),
      if (entrega.telefono != null)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => launchUrl(Uri(scheme: 'tel', path: entrega.telefono)),
            style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 44)),
            icon: const Icon(Icons.phone_outlined, size: 20),
            label: Text(entrega.telefono!, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ),
      if (g.repartidores.isNotEmpty) ...[
        const Etiqueta('Quién lo lleva'),
        DropdownButtonFormField<String>(
          key: ValueKey(actual),
          initialValue: actual,
          isExpanded: true,
          decoration: decoracionCampo(),
          hint: const Text('Elige un repartidor'),
          items: [
            for (final r in g.repartidores)
              DropdownMenuItem(value: r.codigo, child: Text(r.nombre, overflow: TextOverflow.ellipsis)),
          ],
          onChanged: g.guardando
              ? null
              : (codigo) {
                  if (codigo != null && codigo != actual) g.asignar(p, codigo);
                },
        ),
      ],
      if (g.error != null)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(g.error!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.kRed)),
        ),
      const SizedBox(height: 20),
      if (p.estado != 'pendiente')
        BotonGuardar(texto: 'Ya se entregó', guardando: g.guardando, onPressed: () => widget.onTerminar(p, 'entregado')),
      TextButton(
        onPressed: g.guardando ? null : () => widget.onTerminar(p, 'cancelado'),
        style: TextButton.styleFrom(foregroundColor: AppColors.kRed, minimumSize: const Size(0, 44)),
        child: const Text('Cancelar pedido'),
      ),
    ]);
  }
}
