const _sugerido = 0.03;

/// Cuánto tiene que comprar un cliente para ganarlo y qué parte de esa compra le cuesta al dueño (0.027 = 2,7 %).
({num compras, double parte})? costoPremio({required num valor, required int puntos, required int pesosPorPunto}) {
  final compras = puntos * pesosPorPunto;
  return compras > 0 && valor > 0 ? (compras: compras, parte: valor / compras) : null;
}

/// 2,7 % (sin decimal si es exacto).
String porcentaje(double parte) {
  final n = (parte * 1000).round() / 10;
  return '${(n % 1 == 0 ? '${n.toInt()}' : '$n').replaceFirst('.', ',')} %';
}

/// Los puntos con los que el premio cuesta cerca del 3 % de lo que compra el cliente.
int? puntosSugeridos(num valor, int pesosPorPunto) {
  if (valor <= 0 || pesosPorPunto <= 0) return null;
  // sin la imprecisión de los decimales: 100,00000001 no es 101
  final exactos = double.parse((valor / (_sugerido * pesosPorPunto)).toStringAsFixed(6));
  return exactos < 20 ? exactos.ceil().clamp(1, 20) : (exactos / 10).ceil() * 10;
}
