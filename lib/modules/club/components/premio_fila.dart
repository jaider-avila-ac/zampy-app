import 'package:flutter/material.dart' hide MenuTheme;

import '../../menu/public/models/public_menu_model.dart';
import '../models/club.dart';

/// Un premio: a la izquierda qué es y si ya le alcanza, a la derecha los puntos que vale. [puntos]: los que tiene; null
/// si no se ha unido.
class PremioFila extends StatelessWidget {
  const PremioFila({super.key, required this.theme, required this.premio, required this.puntos});

  final MenuTheme theme;
  final Premio premio;
  final int? puntos;

  @override
  Widget build(BuildContext context) {
    final t = theme;
    final tiene = puntos;
    final faltan = tiene == null ? null : (premio.puntos - tiene).clamp(0, premio.puntos);
    final alcanza = faltan == 0;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: t.border))),
      child: Row(children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(premio.nombre, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.text)),
              if (faltan != null)
                Text(alcanza ? 'Pídelo con tu compra' : 'Te faltan ${numero(faltan)}',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: alcanza ? t.primary : t.textMuted)),
              if (faltan != null && !alcanza)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: ExcludeSemantics(
                    child: LinearProgressIndicator(
                      value: tiene! / premio.puntos,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(99),
                      backgroundColor: t.border,
                      color: t.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Column(children: [
          Text(numero(premio.puntos),
              style: TextStyle(fontSize: 18, height: 1.1, fontWeight: FontWeight.w900, color: alcanza ? t.primary : t.text)),
          Text(premio.puntos == 1 ? 'punto' : 'puntos', style: TextStyle(fontSize: 12, color: alcanza ? t.primary : t.text)),
        ]),
      ]),
    );
  }
}
