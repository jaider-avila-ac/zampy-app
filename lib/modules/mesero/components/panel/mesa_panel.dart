import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../context/notificacion_context.dart';
import '../../../../shared/avisos.dart';
import '../../../../shared/confirmar_dialog.dart';
import '../../../club/components/qr_puntos_sheet.dart';
import '../../../menu/public/models/public_menu_model.dart';
import '../../../orders/components/comun/estados_lista.dart';
import '../../../orders/components/comun/hoja_formulario.dart';
import '../../../orders/components/cuentas/adicion_sheet.dart';
import '../../../orders/components/cuentas/corregir_valor_sheet.dart';
import '../../../orders/components/cuentas/movimientos_cuenta.dart';
import '../../../orders/components/cuentas/pago_cuenta_sheet.dart';
import '../../../orders/hooks/eventos_pedidos.dart';
import '../../../orders/models/cuenta_mesa.dart';
import '../../../orders/models/mesa.dart';
import '../../../orders/utils/adiciones.dart';
import '../../hooks/acciones_mesero.dart';
import '../../hooks/use_cuentas_de_mesa.dart';
import '../../utils/estado_ronda.dart';
import '../../utils/tomar_orden.dart';
import '../qr/qr_mesa.dart';
import 'cabecera_mesa.dart';
import 'fuera_del_menu_sheet.dart';
import 'pie_cuenta.dart';
import 'ronda_card.dart';

/// La mesa elegida: su QR, sus cuentas, los pedidos y lo que puede hacer el mesero (equivale a MesaPanel.jsx). Se crea
/// uno por mesa (key), así nunca muestra las cuentas de otra.
class MesaPanel extends StatefulWidget {
  const MesaPanel({
    super.key,
    required this.menu,
    required this.slug,
    required this.mesa,
    required this.catalogo,
    required this.accionesQr,
    required this.onVolver,
    required this.onCambio,
  });

  final String menu;
  final String? slug;
  final Mesa mesa;
  final PublicMenuData? catalogo;
  final AccionesQr accionesQr;
  final VoidCallback? onVolver;
  final VoidCallback onCambio;

  @override
  State<MesaPanel> createState() => _MesaPanelState();
}

class _MesaPanelState extends State<MesaPanel> {
  late final _cuentas = UseCuentasDeMesa(widget.menu, widget.mesa.codigo);
  late final _acciones = AccionesMesero(widget.menu, widget.mesa.codigo, alCambiar: _alCambiar);
  late final EventosPedidos _eventos;

  @override
  void initState() {
    super.initState();
    // otro mesero, el dueño o un cliente cambió algo de esta mesa
    _eventos = EventosPedidos(context.read<NotificacionContext>(), widget.menu, () => _cuentas.recargar(silencioso: true));
    _cuentas.recargar();
  }

  @override
  void dispose() {
    _eventos.cerrar();
    _cuentas.dispose();
    _acciones.dispose();
    super.dispose();
  }

  void _alCambiar() {
    if (!mounted) return;
    _cuentas.recargar(silencioso: true);
    widget.onCambio();
  }

  void _avisar(ResultadoAccion r) {
    if (mounted && r.aviso.isNotEmpty) avisar(context, r.aviso, error: !r.ok);
  }

  Future<void> _cambiarEstado(RondaCuenta r, String estado) async =>
      _avisar(await _acciones.cambiarEstadoRonda(r.codigo, estado));

  Future<void> _cancelarRonda(RondaCuenta r) async {
    const c = Confirmacion('¿Cancelar este pedido?', 'No se preparará ni se cobrará.', 'Sí, cancelar', peligro: true);
    if (await confirmar(context, c, cancelar: 'No, volver')) await _cambiarEstado(r, 'cancelado');
  }

  Future<void> _cancelarCuenta(CuentaMesa cuenta) async {
    const c = Confirmacion('¿Cancelar esta cuenta?', 'Se cancelan todos sus pedidos y no se cobra nada.', 'Sí, cancelar',
        peligro: true);
    if (await confirmar(context, c, cancelar: 'No, volver')) _avisar(await _acciones.cancelar(cuenta.codigo));
  }

  /// Al despedirse, el cliente que no pidió desde su celular todavía puede llevarse sus puntos.
  Future<void> _cerrar(CuentaMesa cuenta) async {
    final r = await _acciones.cerrar(cuenta.codigo);
    _avisar(r);
    if (r.ok && cuenta.qrDePuntos && mounted) {
      await abrirHoja<void>(context, QrPuntosSheet(menu: widget.menu, cuenta: cuenta.codigo));
    }
  }

  void _pagar(CuentaMesa cuenta) => mostrarHoja(
      context, PagoCuentaSheet(cuenta: cuenta, onGuardar: (pago) => _acciones.registrarPago(cuenta.codigo, pago)));

  Future<void> _corregir(CuentaMesa cuenta) async {
    if (await mostrarHoja(context, CorregirValorSheet(menu: widget.menu, cuenta: cuenta))) _alCambiar();
  }

  EnviarItems get _agregarA {
    final cuenta = _cuentas.activa?.codigo;
    return (requestId, items) => _acciones.agregar(cuenta, requestId, items);
  }

  void _fueraDelMenu() =>
      mostrarHoja(context, FueraDelMenuSheet(mesaNombre: widget.mesa.nombre, onAgregar: _agregarA));

  void _adicion(ItemRonda plato) => mostrarHoja(
      context, AdicionSheet(plato: plato, secciones: adicionesDelPlato(plato, widget.catalogo), onAgregar: _agregarA));

  /// Tomar la orden = abrir el mismo menú público en modo mesero; al volver se recargan las cuentas.
  Future<void> _tomarOrden({bool nuevaCuenta = false}) async {
    final slug = widget.slug;
    if (slug == null || slug.isEmpty) {
      return avisar(context, 'No se pudo abrir el menú. Recarga e intenta de nuevo.', error: true);
    }
    await context.push(urlTomarOrden(
        slug,
        DestinoOrden(
          mesaCodigo: widget.mesa.codigo,
          mesaNombre: widget.mesa.nombre,
          cuentaCodigo: nuevaCuenta ? null : _cuentas.activa?.codigo,
          nuevaCuenta: nuevaCuenta,
        )));
    _alCambiar();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([_cuentas, _acciones]),
        builder: (context, _) {
          final activa = _cuentas.activa;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CabeceraMesa(
                mesaNombre: widget.mesa.nombre,
                cuentas: _cuentas.cuentas,
                activa: activa,
                onVolver: widget.onVolver,
                onElegirCuenta: _cuentas.elegir,
                onSeparar: () => _tomarOrden(nuevaCuenta: true),
                onCorregir: () => _corregir(activa!),
                onCancelar: () => _cancelarCuenta(activa!),
              ),
              QrMesa(menu: widget.menu, mesa: widget.mesa, acciones: widget.accionesQr),
              Expanded(child: _pedidos(activa)),
              if (!_cuentas.cargando && _cuentas.error == null)
                PieCuenta(
                  menu: widget.menu,
                  cuenta: activa,
                  cerrando: _acciones.cerrando,
                  onDelMenu: _tomarOrden,
                  onFueraDelMenu: _fueraDelMenu,
                  onPago: () => _pagar(activa!),
                  onCerrar: () => _cerrar(activa!),
                ),
            ],
          );
        },
      );

  Widget _pedidos(CuentaMesa? activa) {
    final rondas = enOrdenDeAtencion(activa?.rondas ?? const []);
    return RefreshIndicator(
      onRefresh: () => _cuentas.recargar(silencioso: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        children: [
          if (_cuentas.error != null)
            ErrorLista(_cuentas.error!)
          else if (_cuentas.cargando)
            const CargandoLista()
          else if (rondas.isEmpty)
            const ListaVacia(icono: Icons.assignment_outlined, texto: 'Todavía no han pedido nada'),
          for (final r in rondas)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: RondaCard(
                key: ValueKey(r.codigo),
                ronda: r,
                actualizando: _acciones.actualizando,
                admiteAdicion: (item) => adicionesDelPlato(item, widget.catalogo).isNotEmpty,
                onCambiarEstado: (e) => _cambiarEstado(r, e),
                onCancelar: () => _cancelarRonda(r),
                onAdicion: _adicion,
              ),
            ),
          if (activa != null) MovimientosCuenta(cuenta: activa),
        ],
      ),
    );
  }
}
