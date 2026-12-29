import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../subscription/components/aviso_cupo.dart';
import '../../../../subscription/components/aviso_sin_cupo.dart';
import '../../../../subscription/components/resumen_catalogo.dart';
import '../../../../subscription/utils/cupo_plan.dart';
import '../editor_models.dart';

// Equivalente al aviso de PlanBadgeBar.jsx y, sin suscripción, a lo que muestra PublishTab.jsx en React.

/// Aviso de cupo de productos lleno o superado, en total o en categorías con foto. Si el plan todavía tiene espacio (o
/// es la prueba gratis) no dibuja nada. Sin suscripción muestra además cuánto lleva y qué plan le sirve.
class LimiteProductosCard extends StatelessWidget {
  const LimiteProductosCard({super.key, required this.menu, required this.onCambio});

  final LiveMenu menu;

  /// Activó la prueba gratis: volver a pedir el menú.
  final Future<void> Function() onCambio;

  @override
  Widget build(BuildContext context) {
    final sub = menu.subscription;
    if (sub.estado.isNotEmpty && sub.tipoPlan == 'trial') return const SizedBox.shrink();

    final soloTexto = {
      for (final c in menu.categories)
        if (c.tipoContenido == 'sin_imagenes') c.codigo,
    };
    final aviso = avisoCupoProductos(
      sub.limites,
      conFotos: menu.products.where((p) => !soloTexto.contains(p.categoryId)).length,
      total: menu.products.length,
    );
    if (sub.estado.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResumenCatalogo(productos: menu.products.length, categorias: menu.categories.length, limites: sub.limites),
          if (aviso != null)
            AvisoSinCupo(
              aviso: aviso,
              menuCodigo: menu.codigo,
              limites: sub.limites,
              onActivada: (_) => onCambio(),
              onVerPlan: menu.esPropio ? () => context.push(_rutaCambiarPlan(sub)) : null,
            ),
        ],
      );
    }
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
