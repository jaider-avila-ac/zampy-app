import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../context/notificacion_context.dart';
import '../../../../shared/app_colors.dart';
import '../../../../shared/responsive.dart';
import '../../hooks/eventos_pedidos.dart';
import '../../hooks/use_historial_pedidos.dart';
import '../../hooks/use_resumen_ventas.dart';
import '../../utils/formato.dart';
import '../comun/estados_lista.dart';
import '../comun/filtro_fechas.dart';
import '../comun/franja_datos.dart';
import '../comun/resumen_ventas_card.dart';
import 'pedido_historial_tile.dart';

/// Los domicilios que ya terminaron (equivale a HistorialPedidosPage.jsx). Los que faltan por entregar están en
/// "Cocina"; lo de las mesas, en "Cuentas".
class HistorialSeccion extends StatefulWidget {
  const HistorialSeccion({super.key, required this.menu, required this.conMesas});

  final String menu;
  final bool conMesas;

  @override
  State<HistorialSeccion> createState() => _HistorialSeccionState();
}

class _HistorialSeccionState extends State<HistorialSeccion> {
  late final _resumen = UseResumenVentas(widget.menu);
  late final _historial = UseHistorialPedidos(widget.menu);
  late final EventosPedidos _eventos;
  String _desde = inicioJornada();
  String _hasta = bogotaHoy();

  @override
  void initState() {
    super.initState();
    _eventos = EventosPedidos(context.read<NotificacionContext>(), widget.menu, () => _recargar(silencioso: true));
    _recargar();
  }

  @override
  void dispose() {
    _eventos.cerrar();
    _resumen.dispose();
    _historial.dispose();
    super.dispose();
  }

  Future<void> _recargar({bool silencioso = false}) => Future.wait([
        _resumen.cargar(_desde, _hasta),
        _historial.cargar(_desde, _hasta, silencioso: silencioso),
      ]);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([_resumen, _historial]),
        builder: (context, _) => RefreshIndicator(
          color: AppColors.kBlue,
          onRefresh: () => _recargar(silencioso: true),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: contenidoPadding(context, maxWidth: 1150, top: 0),
            children: [
              FiltroFechas(
                desde: _desde,
                hasta: _hasta,
                onDesde: (v) => setState(() => _desde = v),
                onHasta: (v) => setState(() => _hasta = v),
                onBuscar: _recargar,
                cargando: _historial.cargando,
              ),
              const SizedBox(height: 8),
              const Text('Zammpy no gestiona pagos. El cobro queda entre el restaurante y el cliente.',
                  style: TextStyle(fontSize: 12, color: AppColors.kTextSecondary)),
              const SizedBox(height: 12),
              ..._totales(context),
              const SizedBox(height: 12),
              if (_historial.error != null) ErrorLista(_historial.error!),
              if (_historial.cargando)
                const CargandoLista()
              else if (_historial.items.isEmpty && _historial.error == null)
                const ListaVacia(icono: Icons.assignment_outlined, texto: 'No hay pedidos terminados en estas fechas')
              else if (_historial.items.isNotEmpty)
                _lista(),
            ],
          ),
        ),
      );

  /// Cuánto se vendió y cuántos pedidos hubo: uno al lado del otro, o uno debajo del otro en celular.
  List<Widget> _totales(BuildContext context) {
    final ventas = ResumenVentasCard(resumen: _resumen.resumen, conMesas: widget.conMesas);
    final conteo = FranjaDatos(datos: [
      (titulo: 'Entregados', valor: '${_historial.metricas.entregados}'),
      (titulo: 'Cancelados', valor: '${_historial.metricas.cancelados}'),
    ]);
    if (!esTablet(context)) return [ventas, const SizedBox(height: 8), conteo];
    return [
      Row(children: [Expanded(child: ventas), const SizedBox(width: 12), Expanded(child: conteo)]),
    ];
  }

  Widget _lista() => TarjetaLista(children: [
        for (final (i, p) in _historial.items.indexed) ...[
          if (i > 0) const Divider(height: 1, color: Color(0xFFF1F5F9)),
          PedidoHistorialTile(
            key: ValueKey(p.codigo),
            pedido: p,
            onValorPagado: (v) => _historial.valorPagadoGuardado(p.codigo, v),
          ),
        ],
        CargarMasBoton(hayMas: _historial.hayMas, cargando: _historial.cargandoMas, onPressed: _historial.cargarMas),
      ]);
}
