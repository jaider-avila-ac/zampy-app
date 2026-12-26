import 'package:flutter/material.dart';

import '../../../../orders/utils/formato.dart' as formato;
import '../../../editor/live/editor_models.dart';
import '../../models/public_menu_model.dart';

// Equivalente a topesGrupo.js y useTopes.js en React.
// Los topes de un producto: opciones con nombre, precio y cuántos elementos deja elegir de sus grupos
// (ej. "2 bolas", $5.000, 2). El backend las guarda como "cantidades".

const maxTopes = 12; // coincide con el backend

/// El grupo toma su tope de lo que se escriba en cada producto.
bool usaTopes(LiveGroup g) => !g.informativo && g.seleccionModo == 'segun_cantidad';

String nombresGrupos(List<LiveGroup> grupos) {
  final lista = [for (final g in grupos) g.name.isEmpty ? 'Sin nombre' : g.name];
  if (lista.length < 2) return lista.firstOrNull ?? '';
  return '${lista.sublist(0, lista.length - 1).join(', ')} y ${lista.last}';
}

String _precioTexto(double p) => p == 0 ? '' : (p == p.roundToDouble() ? p.toInt().toString() : '$p');

class FilaTopeDatos {
  FilaTopeDatos({this.id, String label = '', String precio = '', String cantidad = ''})
      : label = TextEditingController(text: label),
        precio = TextEditingController(text: precio),
        cantidad = TextEditingController(text: cantidad);
  final String? id;
  final TextEditingController label;
  final TextEditingController precio;
  final TextEditingController cantidad;

  String get nombre => label.text.trim();
  int get tope => int.tryParse(cantidad.text.trim()) ?? 0;
  double get valor => double.tryParse(precio.text.trim()) ?? 0;

  /// Lo que verá el cliente: 'El cliente ve "2 bolas" por $5.000 y elige hasta 2 en Sabores.'
  String? resumen(List<LiveGroup> grupos) {
    if (nombre.isEmpty) return null;
    final base = 'El cliente ve "$nombre" por ${formato.precio(valor)}';
    if (grupos.isEmpty) return '$base.';
    return '$base y elige ${tope > 0 ? 'hasta $tope' : 'sin límite'} en ${nombresGrupos(grupos)}.';
  }

  void dispose() {
    label.dispose();
    precio.dispose();
    cantidad.dispose();
  }
}

/// Edición local de los topes de un producto. Siempre hay al menos una fila para llenar.
class TopesProducto {
  TopesProducto(MenuProduct p)
      : _precioBase = _precioTexto(p.price),
        titulo = TextEditingController(text: p.cantidadTitulo ?? ''),
        filas = [
          for (final o in p.cantidades)
            FilaTopeDatos(id: o.id, label: o.label, precio: _precioTexto(o.price), cantidad: o.cantidad?.toString() ?? ''),
        ] {
    if (filas.isEmpty) filas.add(FilaTopeDatos(precio: _precioBase));
    _inicial = '$cuerpo';
  }

  final String _precioBase;
  final TextEditingController titulo;
  final List<FilaTopeDatos> filas;
  late final String _inicial;

  /// Lo que recibe el backend; las filas sin nombre no se guardan.
  Map<String, dynamic> get cuerpo => {
        'titulo': titulo.text.trim().isEmpty ? null : titulo.text.trim(),
        'items': [
          for (final f in filas)
            if (f.nombre.isNotEmpty)
              {
                if (f.id != null && f.id!.isNotEmpty) 'id': f.id,
                'label': f.nombre,
                'price': f.valor,
                'cantidad': f.tope > 0 ? f.tope : null,
              },
        ],
      };

  bool get cambio => '$cuerpo' != _inicial;
  bool get conDatos => filas.any((f) => f.nombre.isNotEmpty || f.cantidad.text.isNotEmpty);

  /// Una fila con número o precio propio pero sin nombre se perdería al guardar.
  bool faltaNombre(FilaTopeDatos f) =>
      f.nombre.isEmpty &&
      (f.cantidad.text.isNotEmpty || (f.precio.text.isNotEmpty && f.precio.text != _precioBase));

  void agregar() => filas.add(FilaTopeDatos());

  void quitar(FilaTopeDatos f) {
    filas.remove(f);
    f.dispose();
    if (filas.isEmpty) filas.add(FilaTopeDatos(precio: _precioBase));
  }

  void dispose() {
    titulo.dispose();
    for (final f in filas) {
      f.dispose();
    }
  }
}
