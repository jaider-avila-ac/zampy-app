import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../shared/app_colors.dart';
import '../../../shared/enlaces_legales.dart';

/// Va donde se puede crear una cuenta, también entrando con Google (equivale a AceptaTerminos.jsx).
class AceptaTerminos extends StatelessWidget {
  const AceptaTerminos({super.key});

  static const _gris = TextStyle(fontSize: 12, height: 1.5, color: AppColors.kTextSecondary);

  Widget _enlace(String texto, String url) => InkWell(
        onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(texto, style: _gris.copyWith(color: AppColors.kBlue, fontWeight: FontWeight.w600)),
        ),
      );

  @override
  Widget build(BuildContext context) => Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text('Al crear tu cuenta aceptas los ', style: _gris),
          _enlace('Términos y condiciones', kTerminos),
          const Text(' y la ', style: _gris),
          _enlace('Política de privacidad', kPrivacidad),
        ],
      );
}
