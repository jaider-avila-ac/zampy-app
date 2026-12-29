import 'package:flutter/material.dart' hide MenuTheme;
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../components/ui/auth_required_modal.dart';
import '../../../shared/accion.dart';
import '../../../shared/enlaces_legales.dart';
import '../../menu/public/components/hoja_menu.dart';
import '../../menu/public/models/public_menu_model.dart';
import 'casilla_menu.dart';

final _condiciones = Uri.parse('$kTerminos#club-de-puntos');

/// Aceptar participar. Las promociones por WhatsApp van aparte y sin marcar.
class UnirseClub extends StatefulWidget {
  const UnirseClub({super.key, required this.theme, required this.negocio, required this.conSesion, required this.onUnirse});

  final MenuTheme theme;
  final String negocio;
  final bool conSesion;
  final Future<void> Function(bool aceptaPromos) onUnirse;

  @override
  State<UnirseClub> createState() => _UnirseClubState();
}

class _UnirseClubState extends State<UnirseClub> with Accion {
  bool _promos = false;

  void _tocar() {
    if (widget.conSesion) {
      intentar(() => widget.onUnirse(_promos));
      return;
    }
    showAuthRequiredDialog(context,
        returnTo: GoRouter.of(context).state.uri.toString(), message: 'Necesitas una cuenta de Zammpy para guardar tus puntos.');
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    final gris = TextStyle(fontSize: 12, color: t.textMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.conSesion)
          CasillaMenu(
            theme: t,
            texto: 'También quiero recibir promociones por WhatsApp',
            marcada: _promos,
            onCambiar: enviando ? null : (v) => setState(() => _promos = v),
          ),
        avisoDeAccion(),
        const SizedBox(height: 4),
        BotonMenu(theme: t, texto: 'Unirme y ganar puntos', enviando: enviando, onPressed: _tocar),
        const SizedBox(height: 8),
        Text(
          widget.conSesion
              ? 'Al unirte aceptas las condiciones y ${widget.negocio} verá tu nombre, tus compras y tus puntos. Puedes salirte cuando quieras.'
              : 'Necesitas una cuenta de Zammpy para guardar tus puntos.',
          style: gris,
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => launchUrl(_condiciones, mode: LaunchMode.externalApplication),
            style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 40)),
            child: Text('Condiciones del club',
                style: gris.copyWith(decoration: TextDecoration.underline, decorationColor: t.textMuted)),
          ),
        ),
      ],
    );
  }
}
