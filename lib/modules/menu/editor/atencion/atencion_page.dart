import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../components/layout/sidebar.dart';
import '../../../../services/mis_menus_service.dart';
import '../../../../shared/app_colors.dart';
import '../../../../shared/app_header.dart';
import '../../../../shared/responsive.dart';
import '../../../cocina/components/cocina_en_vivo.dart';
import '../../../dashboard/models/dashboard_models.dart';
import '../../../orders/components/comun/estados_lista.dart';
import '../../../orders/components/cuentas/cuentas_seccion.dart';
import '../../../orders/components/historial/historial_seccion.dart';
import '../live/editor_tabs_bar.dart';
import '../mesas/mesas_seccion.dart';
import 'barra_secciones.dart';
import 'seccion_atencion.dart';

/// "Cocina, mesas y pedidos" (o "Cocina y pedidos" si el plan no trae mesas): todo lo que se atiende en el día, en una
/// sola entrada del panel (equivale a CocinaYMesasLayout.jsx). Solo para el dueño o un editor.
class AtencionPage extends StatefulWidget {
  const AtencionPage({super.key, required this.codigo, required this.seccion});

  final String codigo;
  final SeccionAtencion seccion;

  @override
  State<AtencionPage> createState() => _AtencionPageState();
}

class _AtencionPageState extends State<AtencionPage> {
  late SeccionAtencion _seccion = widget.seccion;
  MenuResumen? _menu;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarMenu();
  }

  @override
  void didUpdateWidget(AtencionPage anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.seccion != widget.seccion) _seccion = widget.seccion;
  }

  Future<void> _cargarMenu() async {
    setState(() => _error = null);
    try {
      final menu = await MisMenusService.getResumen(widget.codigo);
      if (mounted) setState(() => _menu = menu);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final menu = _menu;
    return Scaffold(
      backgroundColor: AppColors.kBgPage,
      drawer: const AppSidebar(),
      // Mismo header que el editor (nombre + /slug): así no "salta" el layout al cambiar de pestaña
      appBar: AppHeader(
        title: menu?.nombre.isNotEmpty == true ? menu!.nombre : 'Cocina',
        subtitle: menu == null ? null : '/${menu.slug}',
      ),
      body: menu == null ? _sinMenu() : _contenido(menu),
    );
  }

  Widget _sinMenu() => _error == null
      ? const CargandoLista()
      : Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ErrorLista(_error!),
            OutlinedButton.icon(onPressed: _cargarMenu, icon: const Icon(Icons.refresh, size: 16), label: const Text('Reintentar')),
          ]),
        );

  Widget _contenido(MenuResumen menu) {
    if (!menu.puedeGestionar) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Solo el dueño o un editor del menú pueden ver esta sección.',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: AppColors.kTextSecondary)),
        ),
      );
    }
    final secciones = [for (final s in SeccionAtencion.values) if (!s.conMesas || menu.atiendeMesas) s];
    final activa = secciones.contains(_seccion) ? _seccion : SeccionAtencion.cocina;
    final margen = contenidoPadding(context, maxWidth: 1150, top: 12, bottom: 0);

    return Column(children: [
      EditorTabsBar(codigo: widget.codigo, active: 'atencion', esPropio: menu.esPropio, atiendeMesas: menu.atiendeMesas),
      Padding(
        padding: margen.copyWith(bottom: 12),
        child: BarraSecciones(
          secciones: secciones,
          activa: activa,
          // cambia la dirección sin apilar pantallas: atrás vuelve al panel
          onElegir: (s) {
            setState(() => _seccion = s);
            GoRouter.maybeOf(context)?.replace('/menus/${widget.codigo}/cocina-y-mesas/${s.name}');
          },
        ),
      ),
      Expanded(
        child: switch (activa) {
          SeccionAtencion.cocina => Padding(
              padding: EdgeInsets.only(left: margen.left, right: margen.right),
              child: CocinaEnVivo(menu: widget.codigo),
            ),
          SeccionAtencion.historial => HistorialSeccion(menu: widget.codigo, conMesas: menu.atiendeMesas),
          SeccionAtencion.mesas => MesasSeccion(menu: widget.codigo, negocio: menu.nombre),
          SeccionAtencion.cuentas => CuentasSeccion(menu: widget.codigo),
        },
      ),
    ]);
  }
}
