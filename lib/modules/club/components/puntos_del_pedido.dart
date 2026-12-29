import 'package:flutter/material.dart' hide MenuTheme;

import '../../menu/public/models/public_menu_model.dart';
import '../hooks/use_club.dart';
import '../models/club.dart';
import 'unirse_club.dart';

/// Al terminar de pedir: cuántos puntos gana o, si no está en el club, cuántos ganaría. [cuando]: 'recibas tu pedido' |
/// 'se pague la mesa'.
class PuntosDelPedido extends StatelessWidget {
  const PuntosDelPedido({super.key, required this.ctrl, required this.theme, required this.negocio, required this.total, required this.cuando});

  final UseClub ctrl;
  final MenuTheme theme;
  final String negocio;
  final num total;
  final String cuando;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: ctrl,
        builder: (context, _) {
          final t = theme;
          final club = ctrl.club;
          final puntos = club?.puntosDe(total) ?? 0;
          if (club == null || puntos == 0) return const SizedBox.shrink();
          if (club.socio != null) {
            return Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text('Ganarás ${textoPuntos(puntos)} cuando $cuando.',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: t.text)),
            );
          }
          if (!club.puedeUnirse) return const SizedBox.shrink(); // trabaja en el negocio
          return Container(
            margin: const EdgeInsets.only(top: 16),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            decoration: BoxDecoration(
              color: t.surfaceAlt,
              border: Border.all(color: t.border),
              borderRadius: BorderRadius.circular(t.cardRadius.clamp(0, 20)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Con este pedido ganarías ${textoPuntos(puntos)} en $negocio',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.text)),
                UnirseClub(theme: t, negocio: negocio, conSesion: ctrl.conSesion, onUnirse: ctrl.unirse),
              ],
            ),
          );
        },
      );
}
