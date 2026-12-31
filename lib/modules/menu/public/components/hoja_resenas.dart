import 'package:flutter/material.dart' hide MenuTheme;

import '../models/public_menu_model.dart';
import 'hoja_menu.dart';
import 'reviews_section.dart';

// Equivalente a src/modules/menu/public/components/HojaResenas.jsx en React

/// Las reseñas del menú y el formulario para dejar la suya, sin bajar hasta el final.
class HojaResenas extends StatelessWidget {
  const HojaResenas({
    super.key,
    required this.theme,
    required this.menuSlug,
    required this.total,
    required this.esPropio,
    required this.staffMode,
  });

  final MenuTheme theme;
  final String? menuSlug;

  /// Cuántas hay; cambia aquí mismo cuando la persona deja o borra la suya.
  final ValueNotifier<int> total;
  final bool esPropio;
  final bool staffMode;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: total,
        builder: (_, n, contenido) =>
            HojaMenu(theme: theme, titulo: n > 0 ? 'Reseñas ($n)' : 'Reseñas', child: contenido!),
        child: SingleChildScrollView(
          child: ReviewsSection(
            theme: theme,
            menuSlug: menuSlug,
            esPropio: esPropio,
            staffMode: staffMode,
            onCambio: (n) => total.value = (total.value + n).clamp(0, 1 << 31),
          ),
        ),
      );
}
