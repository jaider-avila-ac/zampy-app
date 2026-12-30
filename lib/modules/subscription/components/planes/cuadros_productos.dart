import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';

/// Un cuadrito por cada producto que admite el plan: se ve de una mirada cuánto más cabe en uno que en otro.
class CuadrosProductos extends StatelessWidget {
  const CuadrosProductos({super.key, required this.cantidad, required this.ancho, required this.vivo});

  final int cantidad;
  final double ancho;
  final bool vivo; // el plan elegido

  static const _lado = 7.0, _paso = 10.0;

  @override
  Widget build(BuildContext context) {
    final porFila = ((ancho + _paso - _lado) / _paso).floor().clamp(1, 1000);
    final filas = (cantidad / porFila).ceil();
    return CustomPaint(
      size: Size(ancho, filas * _paso - (_paso - _lado)),
      painter: _Cuadros(cantidad, porFila, vivo ? AppColors.kBlue : const Color(0xFFCBD5E1)),
    );
  }
}

class _Cuadros extends CustomPainter {
  const _Cuadros(this.cantidad, this.porFila, this.color);

  final int cantidad;
  final int porFila;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final tinta = Paint()..color = color;
    for (var i = 0; i < cantidad; i++) {
      final x = (i % porFila) * CuadrosProductos._paso, y = (i ~/ porFila) * CuadrosProductos._paso;
      canvas.drawRRect(
        RRect.fromLTRBR(x, y, x + CuadrosProductos._lado, y + CuadrosProductos._lado, const Radius.circular(2)),
        tinta,
      );
    }
  }

  @override
  bool shouldRepaint(_Cuadros o) => o.cantidad != cantidad || o.porFila != porFila || o.color != color;
}
