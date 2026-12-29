import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../context/notificacion_context.dart';
import '../../../shared/app_colors.dart';
import '../../../shared/app_header.dart';
import '../../../shared/avisos.dart';
import '../../../shared/responsive.dart';
import '../../menu/public/models/public_menu_model.dart';
import '../../orders/components/comun/estados_lista.dart';
import '../../orders/components/comun/hoja_formulario.dart';
import '../../orders/hooks/catalogo_menu.dart';
import '../../orders/hooks/eventos_pedidos.dart';
import '../../orders/models/mesa.dart';
import '../components/historial/mis_mesas.dart';
import '../components/mesas_grid.dart';
import '../components/panel/mesa_panel.dart';
import '../components/pestanas_mesero.dart';
import '../components/qr/cupo_sheet.dart';
import '../components/qr/qr_mesa.dart';
import '../hooks/activacion_qr.dart';
import '../hooks/solicitudes_acceso.dart';
import '../hooks/use_mesas_mesero.dart';

/// Vista del mesero (equivale a MeseroPage.jsx): las mesas y la elegida al lado (en teléfono y tablet vertical, una a la
/// vez) y su historial "Mis mesas". Se refresca en vivo con los eventos del menú.
class MeseroPage extends StatefulWidget {
  const MeseroPage({super.key, required this.codigo});

  final String codigo;

  @override
  State<MeseroPage> createState() => _MeseroPageState();
}

class _MeseroPageState extends State<MeseroPage> {
  late final _mesas = UseMesasMesero(widget.codigo);
  late final _activacion = ActivacionQr(widget.codigo, alCambiar: _mesas.recargar);
  late final SolicitudesAcceso _solicitudes;
  late final EventosPedidos _eventos;
  PublicMenuData? _catalogo;
  String? _mesaCodigo; // por código: siempre se lee la versión al día de la mesa
  bool _enMisMesas = false;

  @override
  void initState() {
    super.initState();
    final notificaciones = context.read<NotificacionContext>();
    _solicitudes = SolicitudesAcceso(notificaciones, widget.codigo);
    _eventos = EventosPedidos(notificaciones, widget.codigo, _mesas.recargar);
    _mesas.addListener(() => _solicitudes.alActualizar(_mesas.mesas));
    _cargar();
  }

  Future<void> _cargar() async {
    await _mesas.cargar();
    final slug = _mesas.resumen?.slug ?? '';
    if (slug.isEmpty) return;
    final catalogo = await cargarCatalogo(slug);
    if (mounted) setState(() => _catalogo = catalogo);
  }

  @override
  void dispose() {
    _eventos.cerrar();
    _solicitudes.dispose();
    _activacion.dispose();
    _mesas.dispose();
    super.dispose();
  }

  Mesa? get _mesa => _mesas.mesas.where((m) => m.codigo == _mesaCodigo && !m.abiertaPorOtro).firstOrNull;

  void _cerrarPanel() => setState(() => _mesaCodigo = null);

  Future<void> _avisarSiFalla(Future<String?> accion) async {
    final error = await accion;
    if (error != null && mounted) avisar(context, error, error: true);
  }

  // con capacidad basta un toque; si no la tiene, se pregunta cuántas personas hay
  void _activar(Mesa m) => m.capacidad == null ? _pedirCupo(m) : _avisarSiFalla(_activacion.activar(m));

  void _pedirCupo(Mesa m) =>
      mostrarHoja(context, CupoSheet(mesa: m, onGuardar: (cupo) => _activacion.guardarCupo(m, cupo)));

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([_mesas, _activacion, _solicitudes]),
        builder: (context, _) {
          final ancho = esAncho(context);
          final mesa = _mesa;
          // con una mesa abierta en pantalla angosta, su propia cabecera reemplaza a la de la página y "atrás" la cierra
          final panelSolo = !ancho && mesa != null && !_enMisMesas;
          return PopScope(
            canPop: !panelSolo,
            onPopInvokedWithResult: (salio, _) {
              if (!salio && panelSolo) _cerrarPanel();
            },
            child: Scaffold(
              backgroundColor: AppColors.kBgPage,
              appBar: panelSolo ? null : AppHeader(title: _mesas.resumen?.nombre ?? 'Mesas'),
              body: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!panelSolo)
                      PestanasMesero(enMisMesas: _enMisMesas, onElegir: (v) => setState(() => _enMisMesas = v)),
                    Expanded(child: _cuerpo(mesa, ancho: ancho)),
                  ],
                ),
              ),
            ),
          );
        },
      );

  Widget _cuerpo(Mesa? mesa, {required bool ancho}) {
    if (_enMisMesas) return MisMesas(menu: widget.codigo);
    if (_mesas.cargando) return const CargandoLista();
    final panel = mesa == null ? null : _panel(mesa, conVolver: !ancho);
    if (!ancho && panel != null) return panel;

    final grilla = MesasGrid(
      mesas: _mesas.mesas,
      error: _mesas.error,
      elegida: mesa?.codigo,
      activando: _activacion.ocupada,
      pideAcceso: _solicitudes.pide,
      onElegir: (m) => setState(() => _mesaCodigo = m.codigo),
      onActivar: _activar,
      onRecargar: _mesas.error == null ? _mesas.recargar : _cargar,
    );
    if (panel == null) return grilla;
    return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(child: grilla),
      const VerticalDivider(width: 1),
      SizedBox(width: 416, child: panel),
    ]);
  }

  Widget _panel(Mesa mesa, {required bool conVolver}) => MesaPanel(
        key: ValueKey(mesa.codigo),
        menu: widget.codigo,
        slug: _mesas.resumen?.slug,
        mesa: mesa,
        catalogo: _catalogo,
        accionesQr: AccionesQr(
          ocupada: _activacion.ocupada,
          onActivar: _activar,
          onBloquear: (m) => _avisarSiFalla(_activacion.bloquear(m)),
          onCupo: _pedirCupo,
        ),
        onVolver: conVolver ? _cerrarPanel : null,
        onCambio: _mesas.recargar,
      );
}
