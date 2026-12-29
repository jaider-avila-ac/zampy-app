import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../../shared/enlaces.dart';
import '../../../orders/models/mesa.dart';
import 'dibujar_cartel.dart';

const _porHoja = 4;
const _anchoCartel = 8.5 * PdfPageFormat.cm;
const _separacion = 0.6 * PdfPageFormat.cm;

/// Los QR de las mesas en uso, en hojas tamaño carta o A4, cuatro por hoja (equivale a ImprimirQrPage.jsx). Abre la
/// ventana de impresión del sistema, que también permite guardarlos en PDF.
Future<void> imprimirQr({required List<Mesa> mesas, required String negocio}) async {
  final carteles = <pw.MemoryImage>[
    for (final m in mesas)
      pw.MemoryImage(await aPng(
          tamanoCartel, (c) => dibujarCartel(c, negocio: negocio, mesa: m.nombre, enlace: enlaceMesa(m.qr!)))),
  ];
  await Printing.layoutPdf(name: 'QR de las mesas', onLayout: (hoja) => hojasDeCarteles(carteles, hoja).save());
}

pw.Document hojasDeCarteles(List<pw.MemoryImage> carteles, PdfPageFormat hoja) {
  final doc = pw.Document();
  for (var i = 0; i < carteles.length; i += _porHoja) {
    doc.addPage(pw.Page(
      pageFormat: hoja.copyWith(
          marginTop: 0.8 * PdfPageFormat.cm,
          marginBottom: 0.8 * PdfPageFormat.cm,
          marginLeft: 0.8 * PdfPageFormat.cm,
          marginRight: 0.8 * PdfPageFormat.cm),
      build: (_) => pw.Center(
        child: pw.Wrap(
          spacing: _separacion,
          runSpacing: _separacion,
          children: [
            for (final c in carteles.skip(i).take(_porHoja))
              pw.Container(
                width: _anchoCartel,
                height: _anchoCartel / tamanoCartel.aspectRatio,
                decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400, width: 0.5)),
                child: pw.Image(c, fit: pw.BoxFit.fill),
              ),
          ],
        ),
      ),
    ));
  }
  return doc;
}
