import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Aviso corto al pie de la pantalla (equivale a useToast de React).
void avisar(BuildContext context, String texto, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(texto), backgroundColor: error ? AppColors.kRed : null));
}
