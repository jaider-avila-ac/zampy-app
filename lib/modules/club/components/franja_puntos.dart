import 'package:flutter/material.dart' hide MenuTheme;

import '../../menu/public/components/hoja_menu.dart';
import '../../menu/public/models/public_menu_model.dart';
import '../../orders/utils/formato.dart';
import '../hooks/use_club.dart';
import '../models/club.dart';
import 'hoja_puntos.dart';

(String, String) _resumen(Club c) {
  final socio = c.socio;
  if (socio == null) {
    return ('Gana puntos con tus compras', '1 punto por cada ${precio(c.pesosPorPunto)}. Cámbialos por premios.');
  }
  final siguiente = c.siguiente;
  return (
    'Tienes ${textoPuntos(socio.puntos)}',
    siguiente == null
        ? 'Ya puedes pedir cualquier premio'
        : 'Te faltan ${numero(siguiente.puntos - socio.puntos)} para ${siguiente.nombre}',
  );
}

/// En el menú: cuántos puntos tiene y qué le falta. Al tocarla se ven los premios. Nada si el negocio no tiene club.
class FranjaPuntos extends StatelessWidget {
  const FranjaPuntos({super.key, required this.ctrl, required this.theme, required this.negocio});

  final UseClub ctrl;
  final MenuTheme theme;
  final String negocio;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: ctrl,
        builder: (context, _) {
          final club = ctrl.club;
          if (club == null) return const SizedBox.shrink();
          final t = theme;
          final (titulo, texto) = _resumen(club);
          final forma = RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(t.cardRadius.clamp(0, 24)),
            side: BorderSide(color: t.border),
          );
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Material(
              color: t.surface,
              shape: forma,
              child: InkWell(
                customBorder: forma,
                onTap: () => abrirHojaMenu<void>(context, HojaPuntos(ctrl: ctrl, theme: t, negocio: negocio)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(children: [
                    Icon(Icons.card_giftcard, size: 24, color: t.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(titulo, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.text)),
                          Text(texto, style: TextStyle(fontSize: 12, color: t.textMuted)),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, size: 20, color: t.textMuted),
                  ]),
                ),
              ),
            ),
          );
        },
      );
}
