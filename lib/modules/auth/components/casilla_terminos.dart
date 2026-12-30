import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../shared/app_colors.dart';
import '../../../shared/enlaces_legales.dart';

/// La persona la marca por sí misma: nunca viene marcada. [falta] avisa que sin ella no se puede seguir
/// (equivale a CasillaTerminos.jsx).
class CasillaTerminos extends StatefulWidget {
  const CasillaTerminos({super.key, required this.marcada, required this.onCambiar, this.falta = false});

  final bool marcada;
  final ValueChanged<bool> onCambiar;
  final bool falta;

  @override
  State<CasillaTerminos> createState() => _CasillaTerminosState();
}

class _CasillaTerminosState extends State<CasillaTerminos> {
  static const _enlace = TextStyle(color: AppColors.kBlue, fontWeight: FontWeight.w600);

  late final _terminos = _abre(kTerminos);
  late final _privacidad = _abre(kPrivacidad);

  static TapGestureRecognizer _abre(String url) =>
      TapGestureRecognizer()..onTap = () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  void dispose() {
    _terminos.dispose();
    _privacidad.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => widget.onCambiar(!widget.marcada),
            borderRadius: BorderRadius.circular(8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: widget.marcada,
                  onChanged: (v) => widget.onCambiar(v ?? false),
                  isError: widget.falta,
                  activeColor: AppColors.kBlue,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text.rich(
                      TextSpan(
                        style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.kTextSecondary),
                        children: [
                          const TextSpan(text: 'Acepto los '),
                          TextSpan(text: 'Términos y condiciones', style: _enlace, recognizer: _terminos),
                          const TextSpan(text: ' y autorizo el tratamiento de mis datos según la '),
                          TextSpan(text: 'Política de privacidad', style: _enlace, recognizer: _privacidad),
                          const TextSpan(text: '.'),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (widget.falta)
            const Padding(
              padding: EdgeInsets.only(left: 12, top: 2),
              child: Text(
                'Marca la casilla para continuar: sin tu autorización no podemos guardar tus datos.',
                style: TextStyle(fontSize: 12, height: 1.4, color: AppColors.kRed),
              ),
            ),
        ],
      );
}
