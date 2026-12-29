import 'package:flutter/material.dart' hide MenuTheme;

import '../../../shared/accion.dart';
import '../../../shared/confirmar_dialog.dart';
import '../../menu/public/components/hoja_menu.dart';
import '../../menu/public/models/public_menu_model.dart';
import '../../orders/utils/formato.dart';
import '../hooks/use_club.dart';
import '../models/club.dart';
import 'casilla_menu.dart';
import 'premio_fila.dart';
import 'tarjeta_puntos.dart';
import 'unirse_club.dart';

/// La tarjeta del cliente, en qué puede usar sus puntos y su participación en el club (equivale a HojaPuntos.jsx).
class HojaPuntos extends StatefulWidget {
  const HojaPuntos({super.key, required this.ctrl, required this.theme, required this.negocio});

  final UseClub ctrl;
  final MenuTheme theme;
  final String negocio;

  @override
  State<HojaPuntos> createState() => _HojaPuntosState();
}

class _HojaPuntosState extends State<HojaPuntos> with Accion {
  Future<void> _salir(int puntos) async {
    final aviso = Confirmacion('¿Salirte del club?',
        'Pierdes tus ${textoPuntos(puntos)} y ${widget.negocio} deja de ver tus datos aquí.', 'Sí, salirme',
        peligro: true);
    if (await confirmar(context, aviso, cancelar: 'No, volver') && mounted) await intentar(widget.ctrl.salir);
  }

  String _comoFunciona(Club c) {
    final ganas =
        'Ganas 1 punto por cada ${precio(c.pesosPorPunto)} que compres. Se suman cuando recibes tu domicilio o pagas la mesa. ';
    final premios = c.compraMinima > 0
        ? 'Los premios van con una compra desde ${precio(c.compraMinima)}: al hacer ese pedido, agregas el tuyo.'
        : 'Los premios van con una compra: al pedir algo del menú, agregas el tuyo.';
    return '$ganas$premios${(c.socio?.puntos ?? 0) > 0 ? ' Cada compra alarga la fecha de tus puntos.' : ''}';
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    return HojaMenu(
      theme: t,
      titulo: 'Tu tarjeta de puntos',
      child: ListenableBuilder(
        listenable: widget.ctrl,
        builder: (context, _) {
          final club = widget.ctrl.club;
          if (club == null) return const SizedBox(height: 120);
          final socio = club.socio;
          return ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            children: [
              TarjetaPuntos(theme: t, negocio: widget.negocio, socio: socio),
              const SizedBox(height: 16),
              Text('Cambia tus puntos por', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.text)),
              const SizedBox(height: 8),
              for (final p in club.premios) PremioFila(theme: t, premio: p, puntos: socio?.puntos),
              Divider(height: 1, color: t.border),
              const SizedBox(height: 16),
              Text(_comoFunciona(club), style: TextStyle(fontSize: 12, height: 1.4, color: t.textMuted)),
              const SizedBox(height: 8),
              avisoDeAccion(),
              if (socio == null && club.puedeUnirse)
                UnirseClub(theme: t, negocio: widget.negocio, conSesion: widget.ctrl.conSesion, onUnirse: widget.ctrl.unirse),
              if (socio != null) ...[
                Divider(height: 16, color: t.border),
                CasillaMenu(
                  theme: t,
                  texto: 'Recibir promociones por WhatsApp',
                  marcada: socio.aceptaPromos,
                  onCambiar: enviando ? null : (v) => intentar(() => widget.ctrl.unirse(v)),
                ),
                if (socio.aceptaPromos && !socio.tieneTelefono)
                  Text('Escribe tu número en tu perfil de Zammpy para que te puedan escribir.',
                      style: TextStyle(fontSize: 12, color: t.textMuted)),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: enviando ? null : () => _salir(socio.puntos),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 44)),
                    child: Text('Salirme del club',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: t.textMuted,
                            decoration: TextDecoration.underline,
                            decorationColor: t.textMuted)),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
