import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../context/notificacion_context.dart';
import '../../../../shared/app_colors.dart';
import '../../../../shared/avisos.dart';
import '../../../../shared/confirmar_dialog.dart';
import '../../../../shared/responsive.dart';
import '../../../orders/components/comun/estados_lista.dart';
import '../../../orders/components/comun/hoja_formulario.dart';
import '../../../orders/hooks/eventos_pedidos.dart';
import '../../../orders/hooks/pagina_cursor.dart' show mensaje;
import '../../../orders/models/mesa.dart';
import 'imprimir_qr.dart';
import 'mesa_card.dart';
import 'mesa_form_sheet.dart';
import 'qr_mesa_sheet.dart';
import 'use_mesas.dart';

/// La sección "Mesas y QR" (equivale a MesasPage.jsx): crear, editar y dejar de usar mesas, y su QR para imprimir. Se
/// refresca en vivo cuando otra persona cambia una mesa o abre o cierra una cuenta.
class MesasSeccion extends StatefulWidget {
  const MesasSeccion({super.key, required this.menu, required this.negocio});

  final String menu;
  final String negocio;

  @override
  State<MesasSeccion> createState() => _MesasSeccionState();
}

class _MesasSeccionState extends State<MesasSeccion> {
  late final _mesas = UseMesas(widget.menu);
  late final EventosPedidos _eventos;
  bool _imprimiendo = false;

  @override
  void initState() {
    super.initState();
    _eventos = EventosPedidos(context.read<NotificacionContext>(), widget.menu, () => _mesas.cargar(silencioso: true));
    _mesas.cargar();
  }

  @override
  void dispose() {
    _eventos.cerrar();
    _mesas.dispose();
    super.dispose();
  }

  Future<void> _formulario([Mesa? mesa]) async {
    final guardada = await abrirHoja<Mesa>(context, MesaFormSheet(menu: widget.menu, mesa: mesa));
    if (guardada != null) _mesas.guardada(guardada);
  }

  void _verQr(Mesa mesa) => abrirHoja<void>(context, QrMesaSheet(mesa: mesa, negocio: widget.negocio));

  /// Hace el cambio, confirmándolo antes si puede dañar algo.
  Future<void> _hacer(Future<void> Function() cambio, [Confirmacion? c]) async {
    if (c != null && !await confirmar(context, c)) return;
    try {
      await cambio();
    } catch (e) {
      if (mounted) avisar(context, mensaje(e, 'No se pudo hacer el cambio.'), error: true);
    }
  }

  // volver a usar una mesa no daña nada: se hace de una vez
  void _alternar(Mesa m) => _hacer(
      () => _mesas.alternar(m),
      m.activo
          ? Confirmacion('¿Dejar de usar ${m.nombre}?',
              'No aparecerá para los meseros y su QR quedará bloqueado. Puedes volver a usarla cuando quieras.', 'Dejar de usar',
              peligro: true)
          : null);

  void _cambiarQr(Mesa m) => _hacer(
      () async {
        final cambiada = await _mesas.cambiarQr(m);
        if (mounted) _verQr(cambiada); // lo que sigue es imprimir el nuevo
      },
      Confirmacion(
          '¿Cambiar el QR de ${m.nombre}?',
          'El QR impreso y la etiqueta NFC de esta mesa dejarán de servir y tendrás que imprimirlo otra vez. Hazlo solo si '
              'alguien está usando mal el actual.',
          'Cambiar QR',
          peligro: true));

  void _eliminar(Mesa m) => _hacer(() => _mesas.eliminar(m),
      Confirmacion('¿Eliminar ${m.nombre}?', 'Se borra la mesa y su QR deja de servir.', 'Eliminar', peligro: true));

  Future<void> _imprimir() async {
    final enUso = [for (final m in _mesas.mesas) if (m.activo && m.qr != null) m];
    if (enUso.isEmpty) return avisar(context, 'No hay mesas en uso para imprimir.');
    setState(() => _imprimiendo = true);
    try {
      await imprimirQr(mesas: enUso, negocio: widget.negocio);
    } catch (_) {
      if (mounted) avisar(context, 'No se pudo abrir la impresión. Intenta de nuevo.', error: true);
    } finally {
      if (mounted) setState(() => _imprimiendo = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _mesas,
        builder: (context, _) => RefreshIndicator(
          color: AppColors.kBlue,
          onRefresh: () => _mesas.cargar(silencioso: true),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: contenidoPadding(context, maxWidth: 1150, top: 0),
            children: [
              if (_mesas.error != null) ErrorLista(_mesas.error!),
              if (_mesas.cargando)
                const CargandoLista()
              else if (_mesas.mesas.isEmpty && _mesas.error == null) ...[
                const ListaVacia(
                  icono: Icons.table_restaurant_outlined,
                  texto: 'Crea tu primera mesa\nCada mesa tiene su QR para que los clientes pidan desde el celular.',
                ),
                Center(child: _botonNueva()),
              ] else ...[
                _botones(),
                const SizedBox(height: 12),
                _tarjetas(context),
              ],
            ],
          ),
        ),
      );

  Widget _botonNueva() => FilledButton.icon(
        onPressed: _formulario,
        style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Nueva mesa'),
      );

  Widget _botones() {
    final estilo = OutlinedButton.styleFrom(
      minimumSize: const Size(0, 44),
      foregroundColor: AppColors.kTextPrimary,
      backgroundColor: Colors.white,
      side: const BorderSide(color: Color(0xFFCBD5E1)),
    );
    return Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.end, children: [
      OutlinedButton.icon(
        onPressed: () => context.push('/mesero/${widget.menu}'),
        style: estilo,
        icon: const Icon(Icons.room_service_outlined, size: 18),
        label: const Text('Atender mesas'),
      ),
      OutlinedButton.icon(
        onPressed: _imprimiendo ? null : _imprimir,
        style: estilo,
        icon: const Icon(Icons.print_outlined, size: 18),
        label: Text(_imprimiendo ? 'Preparando…' : 'Imprimir QR'),
      ),
      _botonNueva(),
    ]);
  }

  Widget _tarjetas(BuildContext context) => AlignedGridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: esAncho(context) ? 3 : (esTablet(context) ? 2 : 1),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        itemCount: _mesas.mesas.length,
        itemBuilder: (_, i) {
          final m = _mesas.mesas[i];
          return MesaCard(
            key: ValueKey(m.codigo),
            mesa: m,
            onVerQr: () => _verQr(m),
            onEditar: () => _formulario(m),
            onAlternar: () => _alternar(m),
            onCambiarQr: () => _cambiarQr(m),
            onEliminar: () => _eliminar(m),
          );
        },
      );
}
