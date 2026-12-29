import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart' show QrCode, QrErrorCorrectLevel, QrImage;

// El cartel de una mesa listo para imprimir: negocio, mesa, QR y qué hacer con él. Las mismas medidas que
// dibujarCartel.js de la web, en píxeles (10 × 14 cm a 254 ppp).
const tamanoCartel = Size(1000, 1400);
const ladoQrSolo = 1024.0;
const _margen = 80.0;
const _ladoQr = 760.0;

/// El QR con su borde blanco. Los cuadros caen en píxeles enteros: queda nítido al imprimirlo.
void dibujarQr(Canvas canvas, String enlace, Rect zona) {
  final qr = QrImage(QrCode.fromData(data: enlace, errorCorrectLevel: QrErrorCorrectLevel.M));
  const borde = 2;
  final modulo = zona.width / (qr.moduleCount + borde * 2);
  double x(int i) => (zona.left + (i + borde) * modulo).roundToDouble();
  double y(int i) => (zona.top + (i + borde) * modulo).roundToDouble();
  final negro = Paint()
    ..color = Colors.black
    ..isAntiAlias = false;

  canvas.drawRect(zona, Paint()..color = Colors.white);
  for (var fila = 0; fila < qr.moduleCount; fila++) {
    for (var col = 0; col < qr.moduleCount; col++) {
      if (qr.isDark(fila, col)) canvas.drawRect(Rect.fromLTRB(x(col), y(fila), x(col + 1), y(fila + 1)), negro);
    }
  }
}

/// Escribe centrado en [y], reduciendo la letra hasta que quepa; si aun así no cabe, lo recorta.
void _texto(Canvas canvas, String valor, double y,
    {required double tamano, required double minimo, required Color color, required FontWeight grosor}) {
  final maximo = tamanoCartel.width - _margen * 2;
  TextPainter pintor(double letra) => TextPainter(
        text: TextSpan(text: valor, style: TextStyle(fontSize: letra, color: color, fontWeight: grosor)),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      );
  var letra = tamano;
  var tp = pintor(letra)..layout();
  while (tp.width > maximo && letra - 4 >= minimo) {
    letra -= 4;
    tp = pintor(letra)..layout();
  }
  if (tp.width > maximo) tp.layout(maxWidth: maximo);
  tp.paint(canvas, Offset((tamanoCartel.width - tp.width) / 2, y - tp.height / 2));
}

void dibujarCartel(Canvas canvas, {required String negocio, required String mesa, required String enlace}) {
  final ancho = tamanoCartel.width;
  canvas
    ..drawRect(Offset.zero & tamanoCartel, Paint()..color = Colors.white)
    ..drawRect(Rect.fromLTWH(0, 0, ancho, 170), Paint()..color = const Color(0xFF4F46E5));
  _texto(canvas, negocio, 88, tamano: 60, minimo: 36, color: Colors.white, grosor: FontWeight.w700);
  _texto(canvas, mesa, 275, tamano: 110, minimo: 48, color: const Color(0xFF0F172A), grosor: FontWeight.w800);
  dibujarQr(canvas, enlace, Rect.fromLTWH((ancho - _ladoQr) / 2, 375, _ladoQr, _ladoQr));
  _texto(canvas, 'Escanea para ver el menú y pedir', 1230,
      tamano: 48, minimo: 30, color: const Color(0xFF0F172A), grosor: FontWeight.w700);
  _texto(canvas, 'Si no está disponible, pídele al mesero que active la mesa', 1300,
      tamano: 32, minimo: 24, color: const Color(0xFF475569), grosor: FontWeight.w400);
}

/// Lo dibujado, como imagen PNG.
Future<Uint8List> aPng(Size tamano, void Function(Canvas) dibujar) async {
  final grabadora = ui.PictureRecorder();
  dibujar(Canvas(grabadora));
  final dibujo = grabadora.endRecording();
  final imagen = await dibujo.toImage(tamano.width.toInt(), tamano.height.toInt());
  dibujo.dispose();
  final datos = await imagen.toByteData(format: ui.ImageByteFormat.png);
  imagen.dispose();
  return datos!.buffer.asUint8List();
}
