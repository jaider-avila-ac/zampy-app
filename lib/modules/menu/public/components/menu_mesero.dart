import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../components/menu_page.dart';
import '../../../../services/mesa_service.dart';
import '../../../mesero/utils/tomar_orden.dart';
import '../hooks/orden.dart';
import '../models/public_menu_model.dart';
import 'franja_menu.dart';
import 'hoja_menu.dart';
import 'hoja_orden.dart';

/// El menú con el que el mesero toma la orden de una mesa (equivale a MenuMesero.jsx).
class MenuMesero extends StatefulWidget {
  const MenuMesero({super.key, required this.menu, required this.slug, required this.destino});

  final PublicMenuData menu;
  final String slug;
  final DestinoOrden destino;

  @override
  State<MenuMesero> createState() => _MenuMeseroState();
}

class _MenuMeseroState extends State<MenuMesero> {
  final _orden = Orden();
  late DestinoOrden _destino = widget.destino;

  @override
  void dispose() {
    _orden.dispose();
    super.dispose();
  }

  Future<void> _enviar(PedidoNuevo pedido) async {
    final r = await MesaService.agregarRonda(
      widget.menu.menuId!,
      _destino.mesaCodigo,
      requestId: pedido.requestId,
      items: pedido.items,
      cuenta: _destino.cuentaCodigo,
      nuevaCuenta: _destino.nuevaCuenta,
      nota: pedido.nota,
    );
    // lo siguiente va a la cuenta que se acaba de usar (si no, tras dividir la mesa se abriría otra cuenta más)
    final cuenta = '${r['ordenCodigo'] ?? ''}';
    if (cuenta.isNotEmpty && mounted) setState(() => _destino = _destino.conCuenta(cuenta));
  }

  Future<void> _verOrden() async {
    final mesa = _destino.mesaNombre;
    final nueva = _destino.nuevaCuenta;
    final volver = await abrirHojaMenu<bool>(
      context,
      HojaOrden(
        orden: _orden,
        theme: widget.menu.theme,
        titulo: 'La orden',
        mesaNombre: mesa,
        textoEnviar: 'Confirmar orden',
        nota: (
          etiqueta: 'Nota o para quién es',
          ejemplo: nueva ? 'Ej: "Camisa azul", "Juan"' : 'Ej: para la señora de gorra roja',
          ayuda: nueva
              ? 'Abre una cuenta nueva y separada en $mesa. Si lo dejas vacío, se numera sola ("Cuenta 2", etc.).'
              : 'Se agrega a la cuenta actual de $mesa.',
        ),
        exito: (titulo: '¡Orden enviada!', texto: 'Se agregó a la cuenta de $mesa.', otra: 'Volver a la mesa'),
        onEnviar: _enviar,
      ),
    );
    if (volver == true && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        FranjaMenu(
          texto: 'Tomando orden para ${_destino.mesaNombre}${_destino.nuevaCuenta ? ' · cuenta nueva' : ''}',
          volver: 'Volver a la mesa',
          onVolver: () => context.pop(),
        ),
        Expanded(
          child: Stack(children: [
            MenuPage(
              menuData: widget.menu,
              menuSlug: widget.slug,
              menuCodigo: widget.menu.menuId,
              isPublished: widget.menu.publicado,
              staffMode: true,
              onAgregar: _orden.agregar,
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: ListenableBuilder(
                listenable: _orden,
                builder: (_, _) => _orden.cantidad == 0
                    ? const SizedBox.shrink()
                    : FloatingActionButton.extended(
                        heroTag: 'orden-mesero',
                        backgroundColor: widget.menu.theme.primary,
                        foregroundColor: Colors.white,
                        onPressed: _verOrden,
                        icon: const Icon(Icons.assignment_outlined),
                        label: Text('La orden · ${_orden.cantidad}'),
                      ),
              ),
            ),
          ]),
        ),
      ]);
}
