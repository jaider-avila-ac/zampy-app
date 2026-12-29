import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../services/api_client.dart';
import '../../../services/suscripcion_service.dart';
import '../../../shared/app_colors.dart';

/// El comprobante de un pago: es privado, se pide con la sesión de quien pagó y no se guarda en el teléfono.
class ComprobantePago extends StatefulWidget {
  const ComprobantePago(this.url, {super.key});
  final String url;

  @override
  State<ComprobantePago> createState() => _ComprobantePagoState();
}

class _ComprobantePagoState extends State<ComprobantePago> {
  late final Future<Uint8List> _imagen = SuscripcionService.getComprobante(widget.url);

  static const _texto = TextStyle(fontSize: 12, color: AppColors.kTextMuted);

  Future<void> _compartir(Uint8List imagen) => Share.shareXFiles([
    XFile.fromData(imagen, mimeType: 'image/png', name: 'comprobante-zammpy.png'),
  ], fileNameOverrides: ['comprobante-zammpy.png']);

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _imagen,
    builder: (_, estado) {
      if (estado.error case final error?) {
        return Text(error is ApiException ? error.message : 'No se pudo cargar el comprobante.', style: _texto);
      }
      final imagen = estado.data;
      if (imagen == null) {
        return const AspectRatio(aspectRatio: 4 / 3, child: Center(child: CircularProgressIndicator()));
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.memory(imagen, fit: BoxFit.fitWidth)),
          TextButton.icon(
            onPressed: () => _compartir(imagen),
            icon: const Icon(Icons.download_outlined, size: 14),
            label: const Text('Guardar o compartir', style: TextStyle(fontSize: 12)),
          ),
        ],
      );
    },
  );
}
