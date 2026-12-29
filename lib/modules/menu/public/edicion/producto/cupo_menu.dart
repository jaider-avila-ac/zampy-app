import 'package:flutter/material.dart';

import '../../../../subscription/components/aviso_sin_cupo.dart';
import '../../../../subscription/components/resumen_catalogo.dart';
import '../../../../subscription/utils/cupo_plan.dart';
import '../../models/public_menu_model.dart';
import 'con_fotos.dart';

/// Lo que ocupa el menú y lo que admite su plan, para avisar en los formularios antes de llenarlos.
/// onActivada: activó la prueba gratis y el cupo cambió · onVerPlan: abrir el plan del menú (null si quien edita no es el
/// dueño, que es quien lo paga)
class CupoMenu {
  const CupoMenu({
    required this.menuCodigo,
    required this.categorias,
    required this.productos,
    required this.limites,
    required this.onActivada,
    this.onVerPlan,
  });

  final String menuCodigo;
  final List<MenuCategory> categorias;
  final List<MenuProduct> productos;
  final LimitesPlan limites;
  final Future<void> Function(LimitesPlan nuevos) onActivada;
  final VoidCallback? onVerPlan;

  /// El aviso si el producto no cabe en esa categoría. moviendo: el que cambia de categoría; null = uno nuevo.
  AvisoDeCupo? avisoProducto(String? categoria, {MenuProduct? moviendo}) {
    final otros = productos.where((p) => p.id != moviendo?.id);
    return avisoCupoProductos(
      limites,
      conFotos: otros.where((p) => conFotos(categoriaPorId(categorias, p.categoryId))).length,
      total: otros.length,
      vaConFoto: conFotos(categoriaPorId(categorias, categoria)),
      moviendo: moviendo != null,
    );
  }

  Widget tarjeta(AvisoDeCupo aviso) => AvisoSinCupo(
        aviso: aviso,
        menuCodigo: menuCodigo,
        limites: limites,
        onActivada: onActivada,
        onVerPlan: onVerPlan,
      );

  /// categorias: cuántas hay, si el formulario tiene la lista más al día
  Widget resumen({int? categorias}) => ResumenCatalogo(
        productos: productos.length,
        categorias: categorias ?? this.categorias.length,
        limites: limites,
      );
}
