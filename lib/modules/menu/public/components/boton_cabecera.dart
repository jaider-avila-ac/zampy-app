import 'package:flutter/material.dart' hide MenuTheme;

import '../models/public_menu_model.dart';

// Equivalente a src/components/BotonCabecera.jsx en React

/// Botón redondo de la cabecera del menú, con los colores del tema. [numero] va debajo del icono si es mayor que cero;
/// [texto] se lee al lado cuando hay ancho (tablet); [fondo] es el color cuando está activo.
class BotonCabecera extends StatelessWidget {
  const BotonCabecera({
    super.key,
    required this.icono,
    required this.etiqueta,
    required this.theme,
    required this.onTap,
    this.texto,
    this.numero = 0,
    this.fondo,
  });

  final IconData icono;
  final String etiqueta;
  final MenuTheme theme;
  final VoidCallback? onTap;
  final String? texto;
  final int numero;
  final Color? fondo;

  @override
  Widget build(BuildContext context) {
    final color = fondo == null ? theme.navText : Colors.white;
    final ancho = texto != null && MediaQuery.sizeOf(context).width >= 700;
    final cuenta = Text(
      numero > 999 ? '999+' : '$numero',
      textScaler: TextScaler.noScaling,
      style: TextStyle(fontSize: ancho ? 12 : 10, height: 1, fontWeight: FontWeight.w700, color: color),
    );
    return Semantics(
      button: true,
      label: numero > 0 ? '$etiqueta ($numero)' : etiqueta,
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: etiqueta,
        excludeFromSemantics: true,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: ancho ? null : 36,
            height: 36,
            margin: const EdgeInsets.only(left: 6),
            padding: ancho ? const EdgeInsets.symmetric(horizontal: 12) : null,
            decoration: BoxDecoration(
              color: fondo ?? theme.navText.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(99),
            ),
            child: ancho
                ? Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [
                    Icon(icono, size: 17, color: color),
                    if (numero > 0) cuenta,
                    Text(texto!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
                  ])
                : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(icono, size: numero > 0 ? 16 : 17, color: color),
                    if (numero > 0) cuenta,
                  ]),
          ),
        ),
      ),
    );
  }
}
