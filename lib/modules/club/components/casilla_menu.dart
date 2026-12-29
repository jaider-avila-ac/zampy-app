import 'package:flutter/material.dart' hide MenuTheme;

import '../../../shared/contraste.dart';
import '../../menu/public/models/public_menu_model.dart';

/// Una casilla con los colores del menú; se marca tocando también el texto.
class CasillaMenu extends StatelessWidget {
  const CasillaMenu({super.key, required this.theme, required this.texto, required this.marcada, required this.onCambiar});

  final MenuTheme theme;
  final String texto;
  final bool marcada;
  final ValueChanged<bool>? onCambiar;

  @override
  Widget build(BuildContext context) => CheckboxListTile(
        value: marcada,
        onChanged: onCambiar == null ? null : (v) => onCambiar!(v == true),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
        dense: true,
        visualDensity: VisualDensity.compact,
        activeColor: theme.primary,
        checkColor: textoSobre(theme.primary),
        side: BorderSide(color: theme.textMuted, width: 1.5),
        title: Text(texto, style: TextStyle(fontSize: 14, color: theme.text)),
      );
}
