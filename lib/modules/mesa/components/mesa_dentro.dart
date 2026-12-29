import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../components/menu_page.dart';
import '../../club/hooks/use_club.dart';
import '../../menu/public/components/franja_menu.dart';
import '../../menu/public/components/hoja_menu.dart';
import '../../menu/public/components/hoja_orden.dart';
import '../../menu/public/hooks/orden.dart';
import '../../menu/public/hooks/use_public_menu.dart';
import '../../menu/public/models/public_menu_model.dart';
import '../../orders/components/comun/hoja_formulario.dart';
import '../hooks/use_cuenta_mesa.dart';
import '../models/mesa_cliente.dart';
import 'barra_mesa.dart';
import 'cuenta_mesa_sheet.dart';
import 'pantalla_mesa.dart';

/// Ya en la mesa: el menú para pedir y la cuenta de todos (solo composición; equivale a MesaDentro.jsx).
class MesaDentro extends StatefulWidget {
  const MesaDentro({super.key, required this.qr, required this.mesa, required this.onFuera});

  final String qr;
  final MesaCliente mesa;
  final VoidCallback onFuera;

  @override
  State<MesaDentro> createState() => _MesaDentroState();
}

class _MesaDentroState extends State<MesaDentro> {
  late final _menu = UsePublicMenu()..load(slug: widget.mesa.menuSlug, staffMode: true); // sin opciones de edición
  late final _cuenta = UseCuentaMesa(widget.qr, alSalir: _salir);
  late final _orden = Orden(clave: widget.qr);

  @override
  void dispose() {
    _menu.dispose();
    _cuenta.dispose();
    _orden.dispose();
    super.dispose();
  }

  // las hojas abiertas (un plato, el pedido, la cuenta) ya no sirven afuera
  void _salir() {
    if (!mounted) return;
    Navigator.of(context).popUntil((r) => r is! PopupRoute);
    widget.onFuera();
  }

  Future<void> _verPedido(UseClub club) async {
    final verCuenta = await abrirHojaMenu<bool>(
      context,
      HojaOrden(
        orden: _orden,
        theme: _menu.menuData!.theme,
        titulo: 'Tu pedido',
        mesaNombre: widget.mesa.mesa,
        nota: (etiqueta: 'Nota para la cocina', ejemplo: 'Ej: todo para compartir', ayuda: null),
        textoEnviar: 'Enviar a la cocina',
        exito: (titulo: '¡Pedido enviado!', texto: 'La cocina ya lo recibió.', otra: 'Ver la cuenta'),
        onEnviar: _cuenta.pedir,
        club: club,
        negocio: widget.mesa.negocio,
      ),
    );
    if (verCuenta == true && mounted) _verCuenta();
  }

  void _verCuenta() => abrirHoja<void>(context, CuentaMesaSheet(ctrl: _cuenta, catalogo: _menu.menuData!));

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _menu,
    builder: (context, _) {
      final m = widget.mesa;
      final menu = _menu.menuData;
      if (_menu.loading) return const CargandoMesa();
      if (menu == null) {
        return PantallaMesa(
          negocio: m.negocio,
          mesa: m.mesa,
          logoUrl: m.logoUrl,
          titulo: 'No pudimos abrir el menú',
          texto: 'Vuelve a escanear el código o habla con el mesero.',
        );
      }
      return ConClub(menu: menu.menuId!, builder: (context, club) => _enElMenu(menu, club));
    },
  );

  Widget _enElMenu(PublicMenuData menu, UseClub club) {
    final m = widget.mesa;
    return Scaffold(
      backgroundColor: menu.theme.bg,
      body: SafeArea(
        child: Column(
          children: [
            FranjaMenu(
              texto: '${m.mesa} · ${m.miNombre}',
              volver: 'Volver',
              onVolver: () => context.canPop() ? context.pop() : context.go('/'),
            ),
            Expanded(
              child: MenuPage(
                menuData: menu,
                menuSlug: m.menuSlug,
                menuCodigo: menu.menuId,
                isPublished: true,
                onAgregar: _orden.agregar,
                club: club,
              ),
            ),
            ListenableBuilder(
              listenable: Listenable.merge([_orden, _cuenta]),
              builder: (_, _) => BarraMesa(
                theme: menu.theme,
                totalCuenta: _cuenta.hayPedidos ? _cuenta.cuenta!.total : null,
                cantidad: _orden.cantidad,
                totalPedido: _orden.total,
                onCuenta: _verCuenta,
                onPedido: () => _verPedido(club),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
