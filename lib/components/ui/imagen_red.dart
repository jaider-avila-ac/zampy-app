import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../services/imagenes_guardadas.dart';

// Pocos tamaños fijos: la misma foto se aprovecha entre pantallas y teléfonos, y son los que acepta el servidor.
const _tamanos = [160, 320, 640, 960, 1440];

final _servidorPropio = RegExp(r'/api/v1/public/media/[^?]+$');
const _aceptaWebp = {'Accept': 'image/webp,image/*'}; // sin esto el servidor manda JPG, que pesa más

/// El tamaño de foto que alcanza para [pixeles] de pantalla.
int tamanoDeFoto(double pixeles) => _tamanos.firstWhere((t) => t >= pixeles, orElse: () => _tamanos.last);

/// La misma foto, pedida a [tamano] a nuestro servidor; cualquier otra dirección (Google…) se devuelve igual.
String urlReducida(String url, int tamano) => _servidorPropio.hasMatch(url) ? '$url?w=$tamano' : url;

/// La foto de [url] para mostrarla a [ancho] (el lado más largo de su caja): se baja, se guarda y se abre en memoria a
/// ese tamaño, nunca en el original.
ImageProvider fotoDeRed(BuildContext context, String url, double ancho) {
  final tamano = tamanoDeFoto(ancho * MediaQuery.devicePixelRatioOf(context));
  final foto = CachedNetworkImageProvider(urlReducida(url, tamano),
      headers: _aceptaWebp, cacheManager: ImagenesGuardadas.gestor);
  return ResizeImage.resizeIfNeeded(tamano, null, foto);
}

/// Todas las fotos de internet de la app. [ancho]: el lado más largo que ocupa en pantalla. Con mala señal lo intenta
/// de nuevo un par de veces antes de mostrar [respaldo].
class ImagenRed extends StatefulWidget {
  const ImagenRed(
    this.url, {
    super.key,
    required this.ancho,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.width,
    this.height,
    this.respaldo = const SizedBox.shrink(),
    this.cargando,
    this.onError,
  });

  final String url;
  final double ancho;
  final BoxFit fit;
  final Alignment alignment;
  final double? width;
  final double? height;
  final Widget respaldo;
  final Widget? cargando;
  final VoidCallback? onError;

  @override
  State<ImagenRed> createState() => _ImagenRedState();
}

class _ImagenRedState extends State<ImagenRed> {
  static const _maxIntentos = 3;
  int _intento = 1;
  Timer? _espera;

  @override
  void didUpdateWidget(ImagenRed anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.url != widget.url) {
      _espera?.cancel();
      _espera = null;
      _intento = 1;
    }
  }

  @override
  void dispose() {
    _espera?.cancel();
    super.dispose();
  }

  Widget _fallo() {
    if (_intento >= _maxIntentos) {
      if (widget.onError case final avisar?) WidgetsBinding.instance.addPostFrameCallback((_) => avisar());
      return widget.respaldo;
    }
    _espera ??= Timer(Duration(seconds: _intento * 2), () {
      _espera = null;
      if (mounted) setState(() => _intento++);
    });
    return widget.cargando ?? widget.respaldo;
  }

  @override
  Widget build(BuildContext context) => Image(
        key: ValueKey((widget.url, _intento)),
        image: fotoDeRed(context, widget.url, widget.ancho),
        fit: widget.fit,
        alignment: widget.alignment,
        width: widget.width,
        height: widget.height,
        gaplessPlayback: true,
        frameBuilder: widget.cargando == null
            ? null
            : (_, foto, cuadro, yaEstaba) => cuadro == null && !yaEstaba ? widget.cargando! : foto,
        errorBuilder: (_, _, _) => _fallo(),
      );
}
