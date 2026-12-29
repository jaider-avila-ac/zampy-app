import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/responsive.dart';
import '../../../cocina/components/cocina_en_vivo.dart';
import '../../../dashboard/models/dashboard_models.dart';
import '../../../orders/components/cuentas/cuentas_seccion.dart';
import '../../../orders/components/historial/historial_seccion.dart';
import '../mesas/mesas_seccion.dart';
import '../shared/pagina_gestion.dart';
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

  @override
  void didUpdateWidget(AtencionPage anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.seccion != widget.seccion) _seccion = widget.seccion;
  }

  @override
  Widget build(BuildContext context) =>
      PaginaGestion(codigo: widget.codigo, activa: 'atencion', titulo: 'Cocina', builder: (_, menu) => _contenido(menu));

  Widget _contenido(MenuResumen menu) {
    final secciones = [for (final s in SeccionAtencion.values) if (!s.conMesas || menu.atiendeMesas) s];
    final activa = secciones.contains(_seccion) ? _seccion : SeccionAtencion.cocina;
    final margen = contenidoPadding(context, maxWidth: 1150, top: 12, bottom: 0);

    return Column(children: [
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
