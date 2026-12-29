import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../context/notificacion_context.dart';
import '../../../../shared/app_colors.dart';
import '../../../../shared/responsive.dart';
import '../../hooks/catalogo_menu.dart';
import '../../hooks/eventos_pedidos.dart';
import '../../hooks/use_cuentas.dart';
import '../../utils/formato.dart';
import '../comun/filtro_fechas.dart';
import 'vista_cuentas.dart';

/// La sección "Cuentas": las mesas abiertas ahora y las cuentas ya cerradas de un rango.
class CuentasSeccion extends StatefulWidget {
  const CuentasSeccion({super.key, required this.menu});

  final String menu;

  @override
  State<CuentasSeccion> createState() => _CuentasSeccionState();
}

class _CuentasSeccionState extends State<CuentasSeccion> {
  late final _enCurso = UseCuentasEnCurso(widget.menu);
  late final _cerradas = UseCuentasCerradas(widget.menu);
  late final _catalogo = CatalogoMenu(widget.menu);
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
    _enCurso.dispose();
    _cerradas.dispose();
    super.dispose();
  }

  Future<void> _buscar({bool silencioso = false}) => _cerradas.cargar(_desde, _hasta, silencioso: silencioso);

  Future<void> _recargar({bool silencioso = false}) =>
      Future.wait([_enCurso.recargar(silencioso: silencioso), _buscar(silencioso: silencioso)]);

  @override
  Widget build(BuildContext context) => RefreshIndicator(
        color: AppColors.kBlue,
        onRefresh: () => _recargar(silencioso: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: contenidoPadding(context, maxWidth: 1150, top: 0),
          children: [
            VistaCuentas(cuentas: _enCurso, menu: widget.menu, catalogo: _catalogo),
            const SizedBox(height: 24),
            ListenableBuilder(
              listenable: _cerradas,
              builder: (_, _) => VistaCuentas(
                cuentas: _cerradas,
                menu: widget.menu,
                catalogo: _catalogo,
                filtro: FiltroFechas(
                  desde: _desde,
                  hasta: _hasta,
                  onDesde: (v) => setState(() => _desde = v),
                  onHasta: (v) => setState(() => _hasta = v),
                  onBuscar: _buscar,
                  cargando: _cerradas.cargando,
                ),
              ),
            ),
          ],
        ),
      );
}
