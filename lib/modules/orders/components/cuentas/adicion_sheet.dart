import 'package:flutter/material.dart';

import '../../../../services/pedido_service.dart';
import '../../../../shared/app_colors.dart';
import '../../../../shared/contador.dart';
import '../../models/cuenta_mesa.dart';
import '../../utils/adiciones.dart';
import '../../utils/formato.dart';
import '../comun/envio.dart';
import '../comun/hoja_formulario.dart';

/// Agregarle algo a un plato ya pedido. Solo se cobra la adición. [secciones]: lo que admite ese plato.
class AdicionSheet extends StatefulWidget {
  const AdicionSheet({super.key, required this.plato, required this.secciones, required this.onAgregar});

  final ItemRonda plato;
  final List<SeccionAdiciones> secciones;
  final EnviarItems onAgregar;

  @override
  State<AdicionSheet> createState() => _AdicionSheetState();
}

class _AdicionSheetState extends State<AdicionSheet> with Envio {
  final _elegidas = <String, Set<String>>{};
  final _nota = TextEditingController();
  final _requestId = PedidoService.nuevoRequestId('ronda');
  int _cantidad = 1;

  num get _unitario => widget.secciones.fold(
      0, (suma, s) => suma + s.opciones.where((o) => _elegida(s, o)).fold<num>(0, (t, o) => t + o.precio));

  bool _elegida(SeccionAdiciones s, OpcionAdicion o) => _elegidas[s.grupo]?.contains(o.id) ?? false;

  @override
  void dispose() {
    _nota.dispose();
    super.dispose();
  }

  void _alternar(SeccionAdiciones s, OpcionAdicion o) => setState(() {
        final actuales = _elegidas.putIfAbsent(s.grupo, () => {});
        if (actuales.remove(o.id)) return;
        if (s.tope == null || actuales.length < s.tope!) actuales.add(o.id);
      });

  void _agregar() =>
      enviar(() => widget.onAgregar(_requestId, [itemAdicion(widget.plato, _elegidas, _cantidad, _nota.text)]));

  @override
  Widget build(BuildContext context) => HojaFormulario(
        titulo: 'Adición para ${widget.plato.nombre}',
        children: [
          for (final s in widget.secciones) ...[
            Etiqueta(s.tope == null ? s.nombre : '${s.nombre} (hasta ${s.tope})'),
            for (final o in s.opciones)
              Padding(padding: const EdgeInsets.only(bottom: 8), child: _Opcion(opcion: o, elegida: _elegida(s, o), onTap: () => _alternar(s, o))),
          ],
          if (widget.plato.cantidad > 1)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [
                const Expanded(child: Text('¿Para cuántos?', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
                Contador(
                  etiqueta: 'Cantidad',
                  valor: _cantidad,
                  max: widget.plato.cantidad,
                  onCambiar: (v) => setState(() => _cantidad = v),
                ),
              ]),
            ),
          CampoNota(controller: _nota),
          avisoDeEnvio(),
          BotonGuardar(
            texto: _unitario > 0 ? 'Agregar · ${precio(_unitario * _cantidad)}' : 'Agregar',
            guardando: enviando,
            onPressed: _unitario > 0 ? _agregar : null,
          ),
        ],
      );
}

class _Opcion extends StatelessWidget {
  const _Opcion({required this.opcion, required this.elegida, required this.onTap});

  final OpcionAdicion opcion;
  final bool elegida;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final estilo = TextStyle(
        fontSize: 14, fontWeight: FontWeight.w500, color: elegida ? const Color(0xFF4338CA) : const Color(0xFF1E293B));
    return Semantics(
      selected: elegida,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: elegida ? AppColors.kBlue : const Color(0xFFCBD5E1), width: elegida ? 2 : 1),
          ),
          child: Row(children: [
            Expanded(child: Text(opcion.nombre, style: estilo)),
            Text('+ ${precio(opcion.precio)}', style: estilo),
            const SizedBox(width: 8),
            Icon(Icons.check, size: 18, color: elegida ? const Color(0xFF4338CA) : Colors.transparent),
          ]),
        ),
      ),
    );
  }
}
