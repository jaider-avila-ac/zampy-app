import '../../menu/public/models/public_menu_model.dart';
import '../models/cuenta_mesa.dart';

// Lo que se le puede agregar a un plato ya pedido: solo opciones con precio, las mismas que acepta el servidor.

typedef OpcionAdicion = ({String id, String nombre, num precio});

/// Un grupo de adiciones. [grupo] vacío = las propias del producto; [tope]: cuántas se pueden elegir (null = sin límite).
class SeccionAdiciones {
  const SeccionAdiciones({required this.grupo, required this.nombre, required this.opciones, this.tope});

  final String grupo;
  final String nombre;
  final int? tope;
  final List<OpcionAdicion> opciones;
}

/// Lo que admite un plato ya pedido; a una adición no se le agrega otra. Vacío sin catálogo.
List<SeccionAdiciones> adicionesDelPlato(ItemRonda plato, PublicMenuData? catalogo) {
  if (catalogo == null || plato.adicionDe != null) return const [];
  final producto = catalogo.products.where((p) => p.id == plato.prodCodigo).firstOrNull;
  if (producto == null || !producto.isVisible) return const [];

  final secciones = [
    SeccionAdiciones(
      grupo: '',
      nombre: 'Adiciones',
      opciones: [for (final e in producto.extras) if (e.price > 0) (id: e.id, nombre: e.label, precio: e.price)],
    ),
    for (final id in producto.grupoIds)
      for (final g in catalogo.grupos.where((g) => g.id == id && g.isActive && !g.informativo))
        SeccionAdiciones(
          grupo: g.id,
          nombre: g.name,
          tope: g.seleccionModo == 'fijo' && (g.seleccionMax ?? 0) > 0 ? g.seleccionMax : null,
          opciones: [for (final i in g.items) if (i.isActive && i.price > 0) (id: i.name, nombre: i.name, precio: i.price)],
        ),
  ];
  return [for (final s in secciones) if (s.opciones.isNotEmpty) s];
}

/// Lo que se envía: a qué plato, cuántos y qué se eligió ([elegidas]: por grupo, los id de opción).
Map<String, dynamic> itemAdicion(ItemRonda plato, Map<String, Set<String>> elegidas, int cantidad, String nota) => {
      'adicionDe': plato.codigo,
      'quantity': cantidad,
      'extras': [for (final id in elegidas[''] ?? const <String>{}) {'id': id}],
      'grupos': [
        for (final e in elegidas.entries)
          if (e.key.isNotEmpty && e.value.isNotEmpty) {'id': e.key, 'selectedItems': e.value.toList()},
      ],
      if (nota.trim().isNotEmpty) 'note': nota.trim(),
    };
