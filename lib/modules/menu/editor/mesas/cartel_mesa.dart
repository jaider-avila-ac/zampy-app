import 'package:flutter/material.dart';

import '../../../../shared/enlaces.dart';
import '../../../orders/models/mesa.dart';
import 'dibujar_cartel.dart';

/// El cartel con el QR de la mesa, igual en pantalla, impreso y compartido (equivale a CartelMesa.jsx).
class CartelMesa extends StatelessWidget {
  const CartelMesa({super.key, required this.mesa, required this.negocio});

  final Mesa mesa;
  final String negocio;

  @override
  Widget build(BuildContext context) => Semantics(
        image: true,
        label: 'Código QR de ${mesa.nombre}',
        child: AspectRatio(
          aspectRatio: tamanoCartel.aspectRatio,
          child: FittedBox(
            child: CustomPaint(size: tamanoCartel, painter: _CartelPainter(mesa.nombre, mesa.qr ?? '', negocio)),
          ),
        ),
      );
}

class _CartelPainter extends CustomPainter {
  const _CartelPainter(this.mesa, this.qr, this.negocio);

  final String mesa;
  final String qr;
  final String negocio;

  @override
  void paint(Canvas canvas, Size size) => dibujarCartel(canvas, negocio: negocio, mesa: mesa, enlace: enlaceMesa(qr));

  @override
  bool shouldRepaint(_CartelPainter o) => o.mesa != mesa || o.qr != qr || o.negocio != negocio;
}
