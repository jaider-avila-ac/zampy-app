import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Un número con − y +, cómodo para el dedo (equivale a Contador.jsx).
class Contador extends StatelessWidget {
  const Contador({super.key, required this.valor, required this.onCambiar, required this.etiqueta, this.min = 1, this.max = 99});

  final int valor;
  final ValueChanged<int> onCambiar;
  final String etiqueta;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) => Semantics(
        label: etiqueta,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          _boton(Icons.remove, 'Quitar uno', valor > min ? () => onCambiar(valor - 1) : null),
          Container(
            constraints: const BoxConstraints(minWidth: 56),
            alignment: Alignment.center,
            child: Text('$valor',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.kTextPrimary)),
          ),
          _boton(Icons.add, 'Agregar uno', valor < max ? () => onCambiar(valor + 1) : null),
        ]),
      );

  Widget _boton(IconData icono, String ayuda, VoidCallback? onTap) => IconButton.outlined(
        tooltip: ayuda,
        onPressed: onTap,
        icon: Icon(icono, size: 20),
        style: IconButton.styleFrom(
          fixedSize: const Size(48, 48),
          foregroundColor: AppColors.kTextPrimary,
          side: const BorderSide(color: Color(0xFFCBD5E1)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
}
