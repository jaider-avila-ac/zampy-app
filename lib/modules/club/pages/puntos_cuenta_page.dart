import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../context/auth_context.dart';
import '../../menu/public/hooks/use_public_menu.dart';
import '../../mesa/components/pantalla_mesa.dart';
import '../components/pedido_con_puntos.dart';
import '../hooks/use_club.dart';
import '../hooks/use_puntos_cuenta.dart';
import '../models/puntos_cuenta.dart';

/// /puntos/:cuenta — lo que abre el QR de puntos del mesero: lo que pidió el cliente y cómo quedarse con sus puntos
/// (equivale a PuntosCuentaPage.jsx).
class PuntosCuentaPage extends StatefulWidget {
  const PuntosCuentaPage({super.key, required this.cuenta});

  final String cuenta;

  @override
  State<PuntosCuentaPage> createState() => _PuntosCuentaPageState();
}

class _PuntosCuentaPageState extends State<PuntosCuentaPage> {
  late final _ctrl = UsePuntosCuenta(widget.cuenta);
  Object? _usuario = const Object(); // ninguno todavía

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auth = context.watch<AuthContext>();
    final usuario = auth.user?['userCodigo'] ?? auth.user?['email'];
    if (auth.loading || usuario == _usuario) return;
    _usuario = usuario;
    _ctrl.recargar();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _ctrl,
        builder: (context, _) {
          final c = _ctrl.cuenta;
          if (c == null) {
            if (_ctrl.error == null) return const CargandoMesa();
            return _ctrl.noExiste
                ? const PantallaMesa(
                    titulo: 'Este código ya no está disponible',
                    texto: 'Sirve hasta un día después de pagar. Pídele al mesero que te muestre el de tu pedido.')
                : PantallaMesa(titulo: 'No pudimos abrir tu pedido', texto: _ctrl.error);
          }
          if (c.estado == EstadoPuntos.usado) {
            return PantallaMesa(
                negocio: c.negocio,
                mesa: c.mesa,
                logoUrl: c.logoUrl,
                titulo: 'Estos puntos ya los sumó otra persona',
                texto: 'Cada pedido da puntos una sola vez.');
          }
          return _ConElEstiloDelMenu(cuenta: c, onSumar: _ctrl.sumar);
        },
      );
}

class _ConElEstiloDelMenu extends StatefulWidget {
  const _ConElEstiloDelMenu({required this.cuenta, required this.onSumar});

  final PuntosCuenta cuenta;
  final Future<void> Function() onSumar;

  @override
  State<_ConElEstiloDelMenu> createState() => _ConElEstiloDelMenuState();
}

class _ConElEstiloDelMenuState extends State<_ConElEstiloDelMenu> {
  late final _menu = UsePublicMenu()..load(slug: widget.cuenta.menuSlug, staffMode: true);

  @override
  void dispose() {
    _menu.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.cuenta;
    return ConClub(
      menu: c.menuCodigo,
      builder: (context, club) => ListenableBuilder(
        listenable: Listenable.merge([_menu, club]),
        builder: (context, _) {
          final menu = _menu.menuData;
          if (!_menu.loading && menu == null) {
            return PantallaMesa(
                negocio: c.negocio,
                mesa: c.mesa,
                logoUrl: c.logoUrl,
                titulo: 'No pudimos abrir tu pedido',
                texto: 'Vuelve a escanear el código.');
          }
          if (menu == null || club.club == null) return const CargandoMesa();
          return Scaffold(
            backgroundColor: menu.theme.bg,
            body: SafeArea(
              child: Stack(fit: StackFit.expand, children: [
                PedidoConPuntos(theme: menu.theme, cuenta: c, ctrl: club, onSumar: widget.onSumar),
                Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    tooltip: 'Volver',
                    onPressed: () => context.canPop() ? context.pop() : context.go('/'),
                    icon: Icon(Icons.arrow_back, color: menu.theme.text),
                  ),
                ),
              ]),
            ),
          );
        },
      ),
    );
  }
}
