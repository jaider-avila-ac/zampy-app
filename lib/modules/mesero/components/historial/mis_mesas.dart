import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';
import '../../../../shared/responsive.dart';
import '../../../club/components/qr_puntos_sheet.dart';
import '../../../orders/components/comun/estados_lista.dart';
import '../../../orders/components/comun/filtro_fechas.dart';
import '../../../orders/components/comun/franja_datos.dart';
import '../../../orders/models/cuenta_mesa.dart';
import '../../../orders/models/mesa.dart' show cuantosPedidos;
import '../../../orders/utils/formato.dart';
import '../../hooks/use_historial_mesero.dart';
import '../../utils/estado_ronda.dart';

/// "Mis mesas": los pedidos del mesero (individual) o sus cuentas cerradas (por mesa) en un rango de fechas (equivale a
/// MisPedidosMesero.jsx).
class MisMesas extends StatefulWidget {
  const MisMesas({super.key, required this.menu});

  final String menu;

  @override
  State<MisMesas> createState() => _MisMesasState();
}

class _MisMesasState extends State<MisMesas> {
  late final _historial = UseHistorialMesero(widget.menu)..cargar();

  @override
  void dispose() {
    _historial.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _historial,
        builder: (context, _) {
          final h = _historial;
          final individual = h.modo == ModoHistorial.individual;
          return RefreshIndicator(
            onRefresh: h.cargar,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: contenidoPadding(context, maxWidth: 720),
              children: [
                SegmentedButton<ModoHistorial>(
                  segments: const [
                    ButtonSegment(value: ModoHistorial.individual, label: Text('Individual')),
                    ButtonSegment(value: ModoHistorial.porMesa, label: Text('Por mesa')),
                  ],
                  selected: {h.modo},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) => h.cambiarModo(s.first),
                ),
                const SizedBox(height: 12),
                FiltroFechas(
                  desde: h.desde,
                  hasta: h.hasta,
                  onDesde: (v) => h.cambiarRango(desde: v),
                  onHasta: (v) => h.cambiarRango(hasta: v),
                  onBuscar: h.cargar,
                  cargando: h.cargando,
                ),
                const SizedBox(height: 14),
                FranjaDatos(datos: [
                  if (individual) ...[
                    (titulo: 'Pedidos', valor: '${h.totalRondas}'),
                    (titulo: 'Cancelados', valor: '${h.cancelados}'),
                  ] else
                    (titulo: 'Cuentas cerradas', valor: '${h.cantidadCuentas}'),
                  (titulo: 'Cobrado', valor: precio(h.totalCobrado)),
                ]),
                const SizedBox(height: 14),
                if (h.error != null) ErrorLista(h.error!),
                if (h.cargando)
                  const CargandoLista()
                else if (individual)
                  if (h.rondas.isEmpty)
                    const ListaVacia(icono: Icons.assignment_outlined, texto: 'Sin pedidos en estas fechas')
                  else
                    ...h.rondas.map((r) => Padding(padding: const EdgeInsets.only(bottom: 8), child: RondaHistorialRow(ronda: r)))
                else if (h.cuentas.isEmpty)
                  const ListaVacia(icono: Icons.receipt_long_outlined, texto: 'No cerraste cuentas en estas fechas')
                else ...[
                  ...h.cuentas.map((c) => Padding(padding: const EdgeInsets.only(bottom: 8), child: _OrdenCard(menu: widget.menu, cuenta: c))),
                  CargarMasBoton(hayMas: h.hayMas, cargando: h.cargandoMas, onPressed: h.cargarMas),
                ],
              ],
            ),
          );
        },
      );
}

/// Un pedido del historial: mesa, hora, estado y total.
class RondaHistorialRow extends StatelessWidget {
  const RondaHistorialRow({super.key, required this.ronda});

  final RondaCuenta ronda;

  @override
  Widget build(BuildContext context) {
    final e = estadoRonda(ronda.estado);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.kCardBorder),
      ),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(ronda.mesaNombre ?? 'Pedido', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
            Text(hora(ronda.creadoEn), style: const TextStyle(fontSize: 11, color: AppColors.kTextMuted)),
          ]),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(color: e.fondo, borderRadius: BorderRadius.circular(20)),
          child: Text(e.label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: e.texto)),
        ),
        const SizedBox(width: 10),
        Text(precio(ronda.total), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
      ]),
    );
  }
}

class _OrdenCard extends StatefulWidget {
  const _OrdenCard({required this.menu, required this.cuenta});

  final String menu;
  final CuentaMesa cuenta;

  @override
  State<_OrdenCard> createState() => _OrdenCardState();
}

class _OrdenCardState extends State<_OrdenCard> {
  bool _abierta = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.cuenta;
    final n = c.rondas.length;
    return TarjetaLista(children: [
      InkWell(
        onTap: () => setState(() => _abierta = !_abierta),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            const Icon(Icons.receipt_outlined, size: 17, color: AppColors.kTextMuted),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(c.mesaNombre, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                Text('${hora(c.cerradaEn)} · ${cuantosPedidos(n)}',
                    style: const TextStyle(fontSize: 11, color: AppColors.kTextMuted)),
              ]),
            ),
            Text(precio(c.total), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
            Icon(_abierta ? Icons.expand_more : Icons.chevron_right, size: 18, color: AppColors.kTextMuted),
          ]),
        ),
      ),
      if (_abierta)
        Container(
          color: const Color(0xFFF8FAFC),
          padding: const EdgeInsets.all(10),
          child: Column(children: [
            for (final r in c.rondas)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: RondaHistorialRow(ronda: RondaCuenta(
                  codigo: r.codigo,
                  estado: r.estado,
                  total: r.total,
                  creadoEn: r.creadoEn,
                  mesaNombre: c.mesaNombre,
                )),
              ),
            BotonQrPuntos(menu: widget.menu, cuenta: c),
          ]),
        ),
    ]);
  }
}
