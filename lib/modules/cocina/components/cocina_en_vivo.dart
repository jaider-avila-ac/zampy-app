import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../context/notificacion_context.dart';
import '../../../shared/app_colors.dart';
import '../../../shared/cada_tanto.dart';
import '../../../shared/confirmar_dialog.dart';
import '../../../shared/pantalla_encendida.dart';
import '../../orders/components/comun/estados_lista.dart';
import '../../orders/components/comun/hoja_formulario.dart';
import '../../orders/hooks/eventos_pedidos.dart';
import '../hooks/use_gestion_domicilios.dart';
import '../hooks/use_tablero_cocina.dart';
import '../models/pedido_cocina.dart';
import '../utils/finales.dart';
import 'detalle_domicilio_sheet.dart';
import 'pedido_cocina_card.dart';
import 'tablero_cocina.dart';

/// El tablero en vivo, igual en el panel del negocio y en la pantalla de quien cocina. No deja que la pantalla se
/// apague. Ocupa todo el alto disponible.
class CocinaEnVivo extends StatefulWidget {
  const CocinaEnVivo({super.key, required this.menu});

  final String menu;

  @override
  State<CocinaEnVivo> createState() => _CocinaEnVivoState();
}

class _CocinaEnVivoState extends State<CocinaEnVivo> {
  late final _tablero = UseTableroCocina(widget.menu);
  late final _gestion = UseGestionDomicilios(widget.menu, recargar: _tablero.recargar);
  late final EventosPedidos _eventos;
  late final CadaTanto _respaldo; // otra pantalla con la misma cuenta, o un aviso que no llegó

  @override
  void initState() {
    super.initState();
    _tablero.addListener(_alCambiarTablero);
    _eventos = EventosPedidos(context.read<NotificacionContext>(), widget.menu, _tablero.recargar);
    _respaldo = CadaTanto(const Duration(seconds: 20), _tablero.recargar);
    _tablero.recargar();
    pantallaEncendida(true);
  }

  @override
  void dispose() {
    pantallaEncendida(false);
    _eventos.cerrar();
    _respaldo.cerrar();
    _gestion.dispose();
    _tablero.dispose();
    super.dispose();
  }

  void _alCambiarTablero() {
    final pedidos = _tablero.pedidos;
    if (pedidos != null) _gestion.prepararPara(pedidos);
  }

  Future<void> _terminar(PedidoCocina pedido, String estado) async {
    _gestion.limpiarError();
    if (await confirmar(context, finales[estado]!, cancelar: 'No, volver')) await _gestion.terminar(pedido, estado);
  }

  void _abrir(PedidoCocina pedido) {
    _gestion.limpiarError();
    mostrarHoja(context, DetalleDomicilioSheet(codigo: pedido.codigo, tablero: _tablero, gestion: _gestion, onTerminar: _terminar));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([_tablero, _gestion]),
        builder: (context, _) {
          final pedidos = _tablero.pedidos;
          if (pedidos == null) {
            return _tablero.error == null ? const CargandoLista() : Center(child: ErrorLista(_tablero.error!));
          }
          final alerta = _tablero.aviso ?? _gestion.error ?? _tablero.error;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (alerta != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(color: AppColors.kRed, borderRadius: BorderRadius.circular(12)),
                  child: Text(alerta,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
                ),
              Expanded(
                child: TableroCocina(
                  pedidos: pedidos,
                  acciones: AccionesTablero(
                    moviendo: _tablero.moviendo,
                    onMover: _tablero.mover,
                    onAbrir: _abrir,
                    onEntregar: (p) => _terminar(p, 'entregado'),
                  ),
                ),
              ),
            ],
          );
        },
      );
}
