import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../shared/app_colors.dart';
import '../../../../shared/avisos.dart';
import '../../../../shared/enlaces.dart';
import '../../../orders/components/comun/hoja_formulario.dart';
import '../../../orders/models/mesa.dart';
import 'cartel_mesa.dart';
import 'dibujar_cartel.dart';

/// El QR de una mesa: compartir solo el QR o el cartel completo, o copiar el enlace para una etiqueta NFC.
class QrMesaSheet extends StatefulWidget {
  const QrMesaSheet({super.key, required this.mesa, required this.negocio});

  final Mesa mesa;
  final String negocio;

  @override
  State<QrMesaSheet> createState() => _QrMesaSheetState();
}

class _QrMesaSheetState extends State<QrMesaSheet> {
  bool _preparando = false;
  bool _copiado = false;

  String get _enlace => enlaceMesa(widget.mesa.qr ?? '');

  Future<void> _compartir(String nombre, Future<Uint8List> Function() imagen) async {
    if (_preparando) return;
    setState(() => _preparando = true);
    try {
      final limpio = '$nombre ${widget.mesa.nombre}'.replaceAll(RegExp(r'[\\/:*?"<>|]'), '-');
      final archivo = File('${Directory.systemTemp.path}/$limpio.png');
      await archivo.writeAsBytes(await imagen());
      await Share.shareXFiles([XFile(archivo.path, mimeType: 'image/png')]);
    } catch (_) {
      if (mounted) avisar(context, 'No se pudo preparar la imagen. Intenta de nuevo.', error: true);
    } finally {
      if (mounted) setState(() => _preparando = false);
    }
  }

  void _compartirQr() => _compartir('QR',
      () => aPng(const Size.square(ladoQrSolo), (c) => dibujarQr(c, _enlace, Offset.zero & const Size.square(ladoQrSolo))));

  void _compartirCartel() => _compartir('Cartel',
      () => aPng(tamanoCartel, (c) => dibujarCartel(c, negocio: widget.negocio, mesa: widget.mesa.nombre, enlace: _enlace)));

  Future<void> _copiar() async {
    await Clipboard.setData(ClipboardData(text: _enlace));
    if (mounted) setState(() => _copiado = true);
  }

  @override
  Widget build(BuildContext context) {
    const alto = Size.fromHeight(46);
    final forma = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
    return HojaFormulario(
      titulo: widget.mesa.nombre,
      children: [
        Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 240),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.kCardBorder),
            ),
            child: CartelMesa(mesa: widget.mesa, negocio: widget.negocio),
          ),
        ),
        const SizedBox(height: 14),
        const Text('Es siempre el mismo: imprímelo una sola vez. Solo funciona cuando el mesero activa la mesa.',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: Color(0xFF475569))),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: _preparando ? null : _compartirQr,
          style: FilledButton.styleFrom(minimumSize: alto, shape: forma),
          icon: const Icon(Icons.share_outlined, size: 18),
          label: const Text('Compartir solo el QR'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _preparando ? null : _compartirCartel,
          style: OutlinedButton.styleFrom(minimumSize: alto, shape: forma, foregroundColor: AppColors.kTextPrimary),
          icon: const Icon(Icons.share_outlined, size: 18),
          label: const Text('Compartir el cartel'),
        ),
        const SizedBox(height: 4),
        TextButton.icon(
          onPressed: _copiar,
          style: TextButton.styleFrom(minimumSize: alto, shape: forma, foregroundColor: const Color(0xFF334155)),
          icon: Icon(_copiado ? Icons.check : Icons.copy, size: 18),
          label: Text(_copiado ? 'Enlace copiado' : 'Copiar enlace para NFC'),
        ),
      ],
    );
  }
}
