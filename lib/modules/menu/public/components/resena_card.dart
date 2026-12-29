import 'package:flutter/material.dart' hide MenuTheme;

import '../../../../components/ui/imagen_red.dart';
import '../../../../shared/menu_acciones.dart';
import '../models/public_menu_model.dart';
import '../models/review_model.dart';

/// Una reseña. Sin [onReportar] no muestra acciones: la propia y las de ejemplo (equivale a ResenaCard.jsx).
class ResenaCard extends StatelessWidget {
  const ResenaCard({super.key, required this.review, required this.theme, this.onReportar, this.onBloquear, this.onDesbloquear});
  final ReviewModel review;
  final MenuTheme theme;
  final VoidCallback? onReportar;
  final VoidCallback? onBloquear;
  final VoidCallback? onDesbloquear;

  @override
  Widget build(BuildContext context) {
    final t = theme;
    final acciones = onReportar != null && !review.bloqueada;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: review.bloqueada
          ? const EdgeInsets.fromLTRB(14, 2, 6, 2)
          : EdgeInsets.fromLTRB(14, acciones ? 4 : 14, acciones ? 2 : 14, 14),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(t.cardRadius),
        border: Border.all(color: t.border),
      ),
      child: review.bloqueada ? _bloqueada() : _contenido(acciones),
    );
  }

  Widget _bloqueada() => Row(
    children: [
      Expanded(
        child: Text(
          'Reseña de alguien que bloqueaste',
          style: TextStyle(fontSize: 13, color: theme.textMuted),
        ),
      ),
      TextButton(
        onPressed: onDesbloquear,
        child: Text(
          'Desbloquear',
          style: TextStyle(color: theme.primary, fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );

  Widget _contenido(bool acciones) {
    final t = theme;
    return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: acciones ? 10 : 0),
            child: _Avatar(
              nombre: review.autorNombre,
              avatar: review.autorAvatar,
              theme: t,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        review.autorNombre,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: t.text,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      review.tiempoRelativo ?? 'hace unos días',
                      style: TextStyle(fontSize: 11, color: t.textMuted),
                    ),
                    if (acciones)
                      MenuAcciones(
                        etiqueta: 'Opciones de la reseña',
                        acciones: [
                          AccionMenu(Icons.flag_outlined, 'Reportar reseña', onReportar!),
                          AccionMenu(Icons.block, 'Bloquear a esta persona', onBloquear!, peligro: true),
                        ],
                      ),
                  ],
                ),
                if (!acciones) const SizedBox(height: 4),
                Padding(
                  padding: EdgeInsets.only(right: acciones ? 12 : 0),
                  child: Text(
                    review.texto,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: t.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.nombre, this.avatar, required this.theme});
  final String nombre;
  final String? avatar;
  final MenuTheme theme;

  @override
  Widget build(BuildContext context) {
    if (avatar != null && avatar!.isNotEmpty) {
      return ClipOval(
        child: ImagenRed(avatar!, ancho: 36, width: 36, height: 36, respaldo: _initials()),
      );
    }
    return _initials();
  }

  Widget _initials() => Container(
    width: 36,
    height: 36,
    decoration: BoxDecoration(color: theme.primary, shape: BoxShape.circle),
    alignment: Alignment.center,
    child: Text(
      nombre.isNotEmpty ? nombre[0].toUpperCase() : '?',
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w700,
        fontSize: 13,
      ),
    ),
  );
}
