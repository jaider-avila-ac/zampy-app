import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../../../shared/confirmar_dialog.dart';
import '../../menu/public/models/public_menu_model.dart';
import '../../orders/components/comun/hoja_formulario.dart';
import '../../orders/components/cuentas/adicion_sheet.dart';
import '../../orders/hooks/pagina_cursor.dart' show mensaje;
import '../../orders/models/cuenta_mesa.dart';
import '../../orders/utils/adiciones.dart';
import '../hooks/use_cuenta_mesa.dart';
import '../models/mesa_cliente.dart';
import 'pedido_mesa_card.dart';
import 'totales_mesa.dart';

/// La cuenta de la mesa: qué pidió cada quien, lo más reciente primero, y cuánto va (equivale a CuentaMesa.jsx).
class CuentaMesaSheet extends StatefulWidget {
  const CuentaMesaSheet({super.key, required this.ctrl, required this.catalogo});

  final UseCuentaMesa ctrl;
  final PublicMenuData catalogo;

  @override
  State<CuentaMesaSheet> createState() => _CuentaMesaSheetState();
}

class _CuentaMesaSheetState extends State<CuentaMesaSheet> {
  String? _cancelando;
  String? _error;

  void _agregar(ItemRonda plato) => mostrarHoja(
        context,
        AdicionSheet(
          plato: plato,
          secciones: adicionesDelPlato(plato, widget.catalogo),
          onAgregar: (requestId, items) => widget.ctrl.pedir((requestId: requestId, items: items, nota: null, premio: null)),
        ),
      );

  Future<void> _cancelar(PedidoMesa p) async {
    const aviso = Confirmacion('¿Cancelar este pedido?', 'No se preparará ni se cobrará.', 'Sí, cancelar', peligro: true);
    if (!await confirmar(context, aviso, cancelar: 'No, volver') || !mounted) return;
    setState(() {
      _cancelando = p.ronda.codigo;
      _error = null;
    });
    try {
      await widget.ctrl.cancelar(p.ronda.codigo);
    } catch (e) {
      if (mounted) setState(() => _error = mensaje(e, 'No se pudo cancelar el pedido.'));
    } finally {
      if (mounted) setState(() => _cancelando = null);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.ctrl,
        builder: (context, _) {
          final cuenta = widget.ctrl.cuenta;
          if (cuenta == null) return const SizedBox.shrink();
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 8, 8),
                child: Row(children: [
                  Expanded(
                    child: Text('La cuenta · ${cuenta.mesa}',
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppColors.kTextPrimary)),
                  ),
                  IconButton(
                    tooltip: 'Cerrar',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 20, color: AppColors.kTextMuted),
                  ),
                ]),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                  children: [
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(_error!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.kRed)),
                      ),
                    for (final p in cuenta.visibles)
                      PedidoMesaCard(
                        key: ValueKey(p.ronda.codigo),
                        pedido: p,
                        admiteAdicion: (i) => adicionesDelPlato(i, widget.catalogo).isNotEmpty,
                        cancelando: _cancelando == p.ronda.codigo,
                        onAdicion: _agregar,
                        onCancelar: () => _cancelar(p),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFE2E8F0)),
              Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 20), child: TotalesMesa(cuenta: cuenta)),
            ],
          );
        },
      );
}
