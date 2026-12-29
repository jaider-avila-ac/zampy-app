import 'package:flutter/foundation.dart';

import '../../../../subscription/utils/cupo_productos.dart';
import '../../models/public_menu_model.dart';
import 'con_fotos.dart';

/// Lo que ocupa el menú y lo que admite su plan, para avisar en los formularios antes de llenarlos.
/// onVerPlan: abrir el plan del menú (null si quien edita no es el dueño, que es quien lo paga)
class CupoMenu {
  const CupoMenu({required this.categorias, required this.productos, required this.limites, this.onVerPlan});

  final List<MenuCategory> categorias;
  final List<MenuProduct> productos;
  final LimitesProductos limites;
  final VoidCallback? onVerPlan;

  /// El aviso si el producto no cabe en esa categoría. moviendo: el que cambia de categoría; null = uno nuevo.
  AvisoCupoProductos? aviso(String? categoria, {MenuProduct? moviendo}) {
    final otros = productos.where((p) => p.id != moviendo?.id);
    return avisoCupoProductos(
      limites,
      conFotos: otros.where((p) => conFotos(categoriaPorId(categorias, p.categoryId))).length,
      total: otros.length,
      vaConFoto: conFotos(categoriaPorId(categorias, categoria)),
      moviendo: moviendo != null,
    );
  }
}
