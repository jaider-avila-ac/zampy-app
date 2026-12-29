import 'package:flutter/material.dart' hide MenuTheme;

import '../../../shared/accion.dart';
import '../../menu/public/components/hoja_menu.dart';
import '../../menu/public/models/public_menu_model.dart';
import '../hooks/use_club.dart';
import '../models/club.dart';
import '../models/puntos_cuenta.dart';
import 'unirse_club.dart';

/// Quedarse con los puntos de un pedido que anotó el mesero. Quien no está en el club se une y suma en un solo toque.
class SumarPuntos extends StatefulWidget {
  const SumarPuntos({super.key, required this.theme, required this.cuenta, required this.ctrl, required this.onSumar});

  final MenuTheme theme;
  final PuntosCuenta cuenta;
  final UseClub ctrl;
  final Future<void> Function() onSumar;

  @override
  State<SumarPuntos> createState() => _SumarPuntosState();
}

class _SumarPuntosState extends State<SumarPuntos> with Accion {
  Future<void> _sumar() async {
    await widget.onSumar();
    await widget.ctrl.recargar();
  }

  Future<void> _unirse(bool promos) async {
    await widget.ctrl.unirse(promos);
    await _sumar();
  }

  Text _aviso(String texto) =>
      Text(texto, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: widget.theme.textMuted));

  Text _titulo(String texto) => Text(texto,
      textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: widget.theme.text));

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    final club = widget.ctrl.club!;
    final puntos = club.puntosDe(widget.cuenta.valor);
    if (puntos == 0) return _aviso('Este pedido no alcanza para ganar un punto.');
    if (widget.cuenta.estado == EstadoPuntos.mia) {
      return Column(children: [
        Icon(Icons.check_circle_outline, size: 44, color: t.primary),
        const SizedBox(height: 8),
        _titulo(widget.cuenta.pagada ? '¡Sumaste ${textoPuntos(puntos)}!' : '¡Listo, son tuyos!'),
        if (!widget.cuenta.pagada) _aviso('Ganarás ${textoPuntos(puntos)} cuando pagues la cuenta.'),
      ]);
    }
    if (!club.puedeUnirse) return _aviso('Quienes trabajan en el negocio no ganan puntos aquí.');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _titulo(club.socio == null ? 'Con este pedido ganarías ${textoPuntos(puntos)}' : 'Este pedido te da ${textoPuntos(puntos)}'),
        const SizedBox(height: 12),
        if (club.socio == null)
          UnirseClub(theme: t, negocio: widget.cuenta.negocio, conSesion: widget.ctrl.conSesion, onUnirse: _unirse)
        else ...[
          avisoDeAccion(),
          BotonMenu(theme: t, texto: 'Sumar mis puntos', enviando: enviando, onPressed: () => intentar(_sumar)),
        ],
      ],
    );
  }
}
