import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../shared/app_colors.dart';
import '../../../shared/enlaces.dart';

/// Lee cualquier código de Zammpy: el de un menú, el de la mesa donde está sentado o el de los puntos de su pedido.
class EscanerQr extends StatefulWidget {
  const EscanerQr({super.key, required this.onRuta});

  /// A dónde lleva el código dentro de la app.
  final void Function(String ruta) onRuta;

  @override
  State<EscanerQr> createState() => _EscanerQrState();
}

class _EscanerQrState extends State<EscanerQr> {
  late final MobileScannerController _ctrl;
  bool _handled = false;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _ctrl = MobileScannerController(formats: const [BarcodeFormat.qrCode]);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    final leidos = [for (final b in capture.barcodes) ?b.rawValue];
    // si hay varios a la vista (la mesa y un afiche), sirve el que sea de Zammpy
    final ruta = leidos.map(rutaDeQr).nonNulls.firstOrNull;
    if (ruta != null) {
      _handled = true;
      widget.onRuta(ruta);
    } else if (leidos.isNotEmpty) {
      _handled = true;
      setState(() => _errorMsg = 'Este código no es de Zammpy');
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _errorMsg = null;
            _handled = false;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height * 0.78;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: SizedBox(
        height: h,
        child: Stack(
          children: [
            MobileScanner(controller: _ctrl, onDetect: _onDetect, errorBuilder: (_, error) => _SinCamara(error)),
            Center(
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  border: Border.all(color: _errorMsg != null ? const Color(0xFFEF4444) : AppColors.kBlue, width: 3),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            if (_errorMsg != null)
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 240),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(color: const Color(0xFFEF4444), borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        _errorMsg!,
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                color: Colors.black54,
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                child: Row(
                  children: [
                    const Icon(Icons.qr_code_scanner_outlined, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Escanear código de Zammpy',
                        style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white, size: 22),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 32,
              left: 0,
              right: 0,
              child: Container(
                color: Colors.black45,
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  _errorMsg == null
                      ? 'Apunta al QR del menú, de tu mesa o de tus puntos'
                      : 'Intenta con otro código QR',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SinCamara extends StatelessWidget {
  const _SinCamara(this.error);

  final MobileScannerException error;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Colors.black,
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          error.errorCode == MobileScannerErrorCode.permissionDenied
              ? 'Para escanear, permite que Zammpy use la cámara en los ajustes de tu celular.'
              : 'No pudimos abrir la cámara. Cierra e intenta de nuevo.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, height: 1.4, color: Colors.white),
        ),
      ),
    ),
  );
}
