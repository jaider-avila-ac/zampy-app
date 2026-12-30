import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';
import '../../../../shared/responsive.dart';
import '../../../orders/components/comun/estados_lista.dart';
import '../shared/funcion_de_otro_plan.dart';
import '../shared/pagina_gestion.dart';
import 'clientes_club.dart';
import 'premios_club.dart';
import 'reglas_club.dart';
import 'use_club_menu.dart';

/// "Clientes frecuentes": el club de puntos del menú (equivale a ClubPage.jsx). Lo manejan el dueño y los editores.
class ClubPage extends StatelessWidget {
  const ClubPage({super.key, required this.codigo});

  final String codigo;

  @override
  Widget build(BuildContext context) => PaginaGestion(
        codigo: codigo,
        activa: 'clientes',
        titulo: 'Clientes frecuentes',
        builder: (context, menu) => menu.tienePuntos
            ? _Club(menu: codigo, negocio: menu.nombre)
            : _OtroPlan(codigo),
      );
}

class _OtroPlan extends StatelessWidget {
  const _OtroPlan(this.codigo);

  final String codigo;

  @override
  Widget build(BuildContext context) => FuncionDeOtroPlan(
        codigo: codigo,
        icono: Icons.card_giftcard,
        titulo: 'Haz que tus clientes vuelvan',
        descripcion: 'Tus clientes ganan puntos cuando compran y los cambian por los premios que tú elijas.',
      );
}

class _Club extends StatefulWidget {
  const _Club({required this.menu, required this.negocio});

  final String menu;
  final String negocio;

  @override
  State<_Club> createState() => _ClubState();
}

class _ClubState extends State<_Club> {
  late final _ctrl = UseClubMenu(widget.menu)..cargar();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _ctrl,
        builder: (context, _) {
          if (_ctrl.otroPlan) return _OtroPlan(widget.menu);
          if (_ctrl.club == null) {
            return _ctrl.error == null ? const CargandoLista() : ErrorPantalla(_ctrl.error!, onReintentar: _ctrl.cargar);
          }
          final reglas = [ReglasClub(ctrl: _ctrl), const SizedBox(height: 16), PremiosClub(ctrl: _ctrl)];
          final clientes = ClientesClub(ctrl: _ctrl, negocio: widget.negocio);
          return RefreshIndicator(
            onRefresh: _ctrl.cargar,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: contenidoPadding(context, maxWidth: 1100),
              children: [
                const Text('Clientes frecuentes',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.kTextPrimary)),
                const SizedBox(height: 4),
                const Text('Tus clientes ganan puntos cuando compran y los cambian por premios. Tú decides cuántos y cuáles.',
                    style: TextStyle(fontSize: 14, color: AppColors.kTextSecondary)),
                const SizedBox(height: 16),
                if (esAncho(context))
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(child: Column(children: reglas)),
                    const SizedBox(width: 16),
                    Expanded(child: clientes),
                  ])
                else ...[...reglas, const SizedBox(height: 16), clientes],
              ],
            ),
          );
        },
      );
}
