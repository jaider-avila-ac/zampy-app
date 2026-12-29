// Equivalente a avisoCupoProductos (src/utils/catalogLimits.js) en React.

/// Cuántos productos admite el plan del menú. `total` incluye el cupo extra, que solo sirve en categorías de solo texto.
/// null = sin dato: no se avisa y decide el servidor.
class LimitesProductos {
  const LimitesProductos({this.conFoto, this.total});

  factory LimitesProductos.fromJson(Map<String, dynamic>? suscripcion) {
    final conFoto = (suscripcion?['limiteProductos'] as num?)?.toInt();
    return LimitesProductos(
      conFoto: conFoto,
      total: (suscripcion?['limiteProductosTotal'] as num?)?.toInt() ?? conFoto,
    );
  }

  final int? conFoto;
  final int? total;
}

/// Por qué el plan no admite un producto.
class AvisoCupoProductos {
  const AvisoCupoProductos(this.titulo, this.detalle);
  final String titulo;
  final String detalle;
}

/// El aviso si el producto no cabe, o null si cabe. Es la misma regla que valida el servidor.
/// conFotos / total: los productos que ya hay (sin contar el que se mueve) · vaConFoto: si su categoría lleva fotos ·
/// moviendo: cambia de categoría, no es nuevo, y por eso no aumenta el total.
AvisoCupoProductos? avisoCupoProductos(
  LimitesProductos limites, {
  required int conFotos,
  required int total,
  bool vaConFoto = true,
  bool moviendo = false,
}) {
  String estado(int hay, int max) => hay > max ? 'superado' : 'alcanzado';
  final maxTotal = limites.total;
  final maxFotos = limites.conFoto;

  if (!moviendo && maxTotal != null && total >= maxTotal) {
    return AvisoCupoProductos(
      'Límite de productos ${estado(total, maxTotal)}',
      'Tienes $total productos y tu plan permite $maxTotal.',
    );
  }
  if (vaConFoto && maxFotos != null && conFotos >= maxFotos) {
    final libres = moviendo || maxTotal == null ? 0 : maxTotal - total;
    return AvisoCupoProductos(
      'Límite de productos con foto ${estado(conFotos, maxFotos)}',
      'Tienes $conFotos productos en categorías con foto y tu plan permite $maxFotos.'
          '${libres > 0 ? ' Puedes agregar $libres más en categorías de solo texto.' : ''}',
    );
  }
  return null;
}
