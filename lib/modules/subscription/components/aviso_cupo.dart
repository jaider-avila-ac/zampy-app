import 'package:flutter/material.dart';

import '../utils/cupo_productos.dart';

// Equivalente a src/modules/subscription/components/AvisoCupo.jsx en React.

/// El plan no admite más productos. onAccion: a dónde lleva el botón (null = sin botón).
class AvisoCupo extends StatelessWidget {
  const AvisoCupo({super.key, required this.aviso, this.texto = 'Actualizar plan', this.onAccion});

  final AvisoCupoProductos aviso;
  final String texto;
  final VoidCallback? onAccion;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: const Color(0xFF0F172A), borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(aviso.titulo,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
                  const SizedBox(height: 2),
                  Text(aviso.detalle, style: const TextStyle(fontSize: 12, color: Color(0xFFCBD5E1))),
                ],
              ),
            ),
            if (onAccion != null)
              TextButton(
                onPressed: onAccion,
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                child: Text(texto, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              ),
          ],
        ),
      );
}
