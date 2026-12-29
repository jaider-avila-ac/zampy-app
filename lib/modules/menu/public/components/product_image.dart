import 'package:flutter/material.dart';

import '../../../../components/ui/imagen_red.dart';

/// La foto de un producto; sin foto (o si no carga), el logo del menú atenuado. [ancho]: el lado más largo de su caja.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.url,
    required this.ancho,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.width,
    this.height,
    this.backgroundColor = const Color(0xFFF1F5F9),
    this.foregroundColor = const Color(0xFFCBD5E1),
    this.logoUrl,
  });

  final String? url;
  final double ancho;
  final String? logoUrl;
  final BoxFit fit;
  final Alignment alignment; // qué parte de la foto se ve (la elige el dueño)
  final double? width;
  final double? height;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final foto = url;
    if (foto == null || foto.isEmpty) return _fallback();
    return ImagenRed(
      foto,
      ancho: ancho,
      fit: fit,
      alignment: alignment,
      width: width,
      height: height,
      cargando: _placeholder(),
      respaldo: _fallback(),
    );
  }

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      color: backgroundColor,
      alignment: Alignment.center,
      child: SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(
          strokeWidth: 1.5,
          color: foregroundColor,
        ),
      ),
    );
  }

  Widget _fallback() {
    final logo = logoUrl;
    return Container(
      width: width,
      height: height,
      color: backgroundColor,
      alignment: Alignment.center,
      // Sin foto del producto: se muestra el logo del menú atenuado (si no hay logo o no carga,
      // cae al ícono genérico).
      child: logo != null && logo.isNotEmpty
          ? FractionallySizedBox(
              widthFactor: 0.4,
              heightFactor: 0.4,
              child: Opacity(
                opacity: 0.3,
                child: ImagenRed(logo, ancho: 160, fit: BoxFit.contain, respaldo: Icon(
                    Icons.restaurant_outlined,
                    size: 26,
                    color: foregroundColor,
                  )),
              ),
            )
          : Icon(
              Icons.restaurant_outlined,
              size: 26,
              color: foregroundColor,
            ),
    );
  }
}
