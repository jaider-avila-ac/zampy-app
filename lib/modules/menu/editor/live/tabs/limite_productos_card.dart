import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../subscription/components/aviso_cupo.dart';
import '../../../../subscription/utils/cupo_productos.dart';
import '../editor_models.dart';

// Equivalente al aviso de PlanBadgeBar.jsx en React.

/// Aviso de cupo de productos lleno o superado, en total o en categorías con foto. Si el plan todavía tiene espacio (o
/// es la prueba gratis) no dibuja nada.
class LimiteProductosCard extends StatelessWidget {
  const LimiteProductosCard({super.key, required this.menu});

  final LiveMenu menu;

  @override
  Widget build(BuildContext context) {
    final sub = menu.subscription;
    if (sub.estado.isEmpty || sub.tipoPlan == 'trial') return const SizedBox.shrink();

    final soloTexto = {
      for (final c in menu.categories)
        if (c.tipoContenido == 'sin_imagenes') c.codigo,
    };
    final aviso = avisoCupoProductos(
      sub.limitesProductos,
      conFotos: menu.products.where((p) => !soloTexto.contains(p.categoryId)).length,
      total: menu.products.length,
    );
    if (aviso == null) return const SizedBox.shrink();
    return AvisoCupo(
      aviso: aviso,
      // el plan lo elige y lo paga solo el dueño
      onAccion: menu.esPropio ? () => context.push(_rutaCambiarPlan(sub)) : null,
    );
  }

  // con el plan al día la página de planes se devuelve sola: el cambio se paga aparte, como en React
  String _rutaCambiarPlan(LiveSubscription sub) =>
      sub.activa ? '/billing/${menu.codigo}/checkout?tipo=upgrade' : '/menus/${menu.codigo}/planes';
}
