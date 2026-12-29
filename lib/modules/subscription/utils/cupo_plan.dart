// Equivalente a src/utils/catalogLimits.js en React.

/// La prueba gratis mientras el menú no tiene suscripción. disponible: puede activarla · activada: ya usa su cupo ·
/// dias: los que durará desde que publique.
class PruebaPrevia {
  const PruebaPrevia({
    this.disponible = false,
    this.activada = false,
    this.dias = 0,
    this.limiteProductos = 0,
    this.limiteCategorias = 0,
  });

  factory PruebaPrevia.fromJson(Map<String, dynamic> j) => PruebaPrevia(
        disponible: j['disponible'] == true,
        activada: j['activada'] == true,
        dias: (j['dias'] as num?)?.toInt() ?? 0,
        limiteProductos: (j['limiteProductos'] as num?)?.toInt() ?? 0,
        limiteCategorias: (j['limiteCategorias'] as num?)?.toInt() ?? 0,
      );

  final bool disponible;
  final bool activada;
  final int dias;
  final int limiteProductos;
  final int limiteCategorias;
}

/// Lo que admite el plan. `total` incluye el cupo extra, que solo sirve para lo que es de solo texto. null = sin dato: no
/// se avisa y decide el servidor.
typedef Tope = ({int? conFoto, int? total});

/// Los cupos del menú, del `subscription` que manda el servidor.
class LimitesPlan {
  const LimitesPlan({
    this.productos = (conFoto: null, total: null),
    this.categorias = (conFoto: null, total: null),
    this.prueba,
    this.planRecomendado,
  });

  factory LimitesPlan.fromJson(Map<String, dynamic>? suscripcion) {
    Tope tope(String campo) {
      final conFoto = (suscripcion?[campo] as num?)?.toInt();
      return (conFoto: conFoto, total: (suscripcion?['${campo}Total'] as num?)?.toInt() ?? conFoto);
    }

    final prueba = suscripcion?['prueba'];
    return LimitesPlan(
      productos: tope('limiteProductos'),
      categorias: tope('limiteCategorias'),
      prueba: prueba is Map ? PruebaPrevia.fromJson(Map<String, dynamic>.from(prueba)) : null,
      planRecomendado: suscripcion?['planRecomendado'] as String?,
    );
  }

  final Tope productos;
  final Tope categorias;

  /// null cuando el menú ya tiene suscripción.
  final PruebaPrevia? prueba;

  /// El plan de pago más barato en el que cabe el catálogo de hoy, mientras no tiene suscripción.
  final String? planRecomendado;
}

/// Por qué el plan no admite uno más.
class AvisoDeCupo {
  const AvisoDeCupo(this.titulo, this.detalle);
  final String titulo;
  final String detalle;
}

AvisoDeCupo? _aviso(
  Tope tope, {
  required String que,
  required String queConFoto,
  required String dondeQuedan,
  required int conFotos,
  required int total,
  required bool vaConFoto,
  bool moviendo = false,
}) {
  String estado(int hay, int max) => hay > max ? 'superado' : 'alcanzado';
  final (conFoto: maxFotos, total: maxTotal) = tope;

  if (!moviendo && maxTotal != null && total >= maxTotal) {
    return AvisoDeCupo('Límite de $que ${estado(total, maxTotal)}', 'Tienes $total $que y tu plan permite $maxTotal.');
  }
  if (vaConFoto && maxFotos != null && conFotos >= maxFotos) {
    final libres = moviendo || maxTotal == null ? 0 : maxTotal - total;
    return AvisoDeCupo(
      'Límite de $que con foto ${estado(conFotos, maxFotos)}',
      'Tienes $conFotos $queConFoto y tu plan permite $maxFotos.'
          '${libres > 0 ? ' Puedes agregar $libres más $dondeQuedan.' : ''}',
    );
  }
  return null;
}

/// El aviso si el producto no cabe, o null si cabe. Es la misma regla que valida el servidor.
/// conFotos / total: los productos que ya hay (sin contar el que se mueve) · vaConFoto: si su categoría lleva fotos ·
/// moviendo: cambia de categoría, no es nuevo, y por eso no aumenta el total.
AvisoDeCupo? avisoCupoProductos(
  LimitesPlan limites, {
  required int conFotos,
  required int total,
  bool vaConFoto = true,
  bool moviendo = false,
}) =>
    _aviso(limites.productos,
        que: 'productos',
        queConFoto: 'productos en categorías con foto',
        dondeQuedan: 'en categorías de solo texto',
        conFotos: conFotos,
        total: total,
        vaConFoto: vaConFoto,
        moviendo: moviendo);

/// El aviso si no cabe otra categoría, o null si cabe.
AvisoDeCupo? avisoCupoCategorias(
  LimitesPlan limites, {
  required int conFotos,
  required int total,
  required bool vaConFoto,
}) =>
    _aviso(limites.categorias,
        que: 'categorías',
        queConFoto: 'categorías con foto',
        dondeQuedan: 'de solo texto',
        conFotos: conFotos,
        total: total,
        vaConFoto: vaConFoto);
