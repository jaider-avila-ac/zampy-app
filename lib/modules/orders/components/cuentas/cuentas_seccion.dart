import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../context/notificacion_context.dart';
import '../../../../services/pedido_service.dart';
import '../../../../shared/app_colors.dart';
import '../../../../shared/responsive.dart';
import '../../hooks/eventos_pedidos.dart';
import '../../hooks/use_cuentas.dart';
import '../../models/cuenta_mesa.dart';
import '../../utils/formato.dart';
import '../comun/estados_lista.dart';
import '../comun/filtro_fechas.dart';
import '../comun/franja_datos.dart';
import '../comun/hoja_formulario.dart';
import 'corregir_valor_sheet.dart';
import 'cuenta_tile.dart';
import 'mesas_abiertas.dart';
import 'pago_cuenta_sheet.dart';
import 'ventas_por_mesero.dart';

/// La sección "Cuentas": cuánto va en las mesas abiertas (se manejan en Atender mesas) y las ya cerradas de un rango
/// (equivale a CuentasMesasPage.jsx).
class CuentasSeccion extends StatefulWidget {
  const CuentasSeccion({super.key, required this.menu});

  final String menu;

  @override
  State<CuentasSeccion> createState() => _CuentasSeccionState();
}

class _CuentasSeccionState extends State<CuentasSeccion> {
  late final _abiertas = UseCuentasEnCurso(widget.menu);
  late final _cerradas = UseCuentasCerradas(widget.menu);
  late final EventosPedidos _eventos;
  String _desde = bogotaHoy();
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
    _abiertas.dispose();
    _cerradas.dispose();
    super.dispose();
  }

  Future<void> _buscar({bool silencioso = false}) => _cerradas.cargar(_desde, _hasta, silencioso: silencioso);

  Future<void> _recargar({bool silencioso = false}) => Future.wait([_abiertas.cargar(), _buscar(silencioso: silencioso)]);

  Future<void> _abrir(Widget hoja) async {
    if (await mostrarHoja(context, hoja)) await _buscar(silencioso: true);
  }

  void _corregir(CuentaMesa c) => _abrir(CorregirValorSheet(menu: widget.menu, cuenta: c));

  void _pagar(CuentaMesa c) => _abrir(PagoCuentaSheet(
      cuenta: c, onGuardar: (pago) => PedidoService.registrarPagoCuenta(widget.menu, c.codigo, pago)));

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([_abiertas, _cerradas]),
        builder: (context, _) => RefreshIndicator(
          color: AppColors.kBlue,
          onRefresh: () => _recargar(silencioso: true),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: contenidoPadding(context, maxWidth: 1150, top: 0),
            children: [
              if (_abiertas.cuentas.isNotEmpty)
                MesasAbiertas(cuentas: _abiertas.cuentas, onAtender: () => context.push('/mesero/${widget.menu}')),
              FiltroFechas(
                desde: _desde,
                hasta: _hasta,
                onDesde: (v) => setState(() => _desde = v),
                onHasta: (v) => setState(() => _hasta = v),
                onBuscar: _buscar,
                cargando: _cerradas.cargando,
              ),
              const SizedBox(height: 12),
              if (_cerradas.error != null) ErrorLista(_cerradas.error!),
              if (_cerradas.cargando) const CargandoLista() else ..._cerradasDelRango(),
            ],
          ),
        ),
      );

  List<Widget> _cerradasDelRango() => [
        FranjaDatos(datos: [
          (titulo: 'Cuentas cerradas', valor: '${_cerradas.cantidad}'),
          (titulo: 'Vendido en mesas', valor: precio(_cerradas.total)),
        ]),
        const SizedBox(height: 12),
        VentasPorMesero(ventas: _cerradas.ventasPorMesero),
        if (_cerradas.items.isEmpty)
          const ListaVacia(icono: Icons.receipt_long_outlined, texto: 'No se cerraron cuentas en estas fechas')
        else
          TarjetaLista(children: [
            for (final (i, c) in _cerradas.items.indexed) ...[
              if (i > 0) const Divider(height: 1, color: Color(0xFFF1F5F9)),
              CuentaTile(
                  key: ValueKey(c.codigo), menu: widget.menu, cuenta: c, onCorregir: () => _corregir(c), onPago: () => _pagar(c)),
            ],
            CargarMasBoton(hayMas: _cerradas.hayMas, cargando: _cerradas.cargandoMas, onPressed: _cerradas.cargarMas),
          ]),
      ];
}
