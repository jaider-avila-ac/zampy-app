import 'package:flutter/material.dart';

import '../../../../services/pedido_service.dart';
import '../../models/cuenta_mesa.dart';
import '../../utils/formato.dart';
import '../comun/envio.dart';
import '../comun/hoja_formulario.dart';

/// Corregir cuánto vale una cuenta: se escribe el valor correcto y el motivo; la diferencia queda registrada como
/// cargo o descuento con el nombre de quien la hizo. Se crea al abrir (el requestId evita aplicarla dos veces).
class CorregirValorSheet extends StatefulWidget {
  const CorregirValorSheet({super.key, required this.menu, required this.cuenta});

  final String menu;
  final CuentaMesa cuenta;

  @override
  State<CorregirValorSheet> createState() => _CorregirValorSheetState();
}

class _CorregirValorSheetState extends State<CorregirValorSheet> with Envio {
  final _form = GlobalKey<FormState>();
  final _valor = TextEditingController();
  final _motivo = TextEditingController();
  final _requestId = PedidoService.nuevoRequestId('ajuste');
  late final num _actual = widget.cuenta.valor; // el que la persona está viendo al corregir

  num get _diferencia => (num.tryParse(_valor.text.trim()) ?? _actual) - _actual;

  @override
  void dispose() {
    _valor.dispose();
    _motivo.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_form.currentState!.validate()) return;
    enviar(() => PedidoService.crearAjusteCuenta(widget.menu, widget.cuenta.codigo,
        tipo: _diferencia > 0 ? 'CARGO' : 'DESCUENTO',
        valor: _diferencia.abs(),
        motivo: _motivo.text.trim(),
        requestId: _requestId));
  }

  @override
  Widget build(BuildContext context) => Form(
        key: _form,
        child: HojaFormulario(
          titulo: 'Corregir valor',
          subtitulo: '${widget.cuenta.mesaNombre} · ahora vale ${precio(_actual)}',
          children: [
            const Etiqueta('Valor correcto'),
            CampoPesos(
              controller: _valor,
              autofocus: true,
              onChanged: (_) => setState(() {}),
              ayuda: _diferencia == 0 ? null : 'Se ${_diferencia > 0 ? 'suman' : 'descuentan'} ${precio(_diferencia.abs())}',
              validator: (v) => num.tryParse((v ?? '').trim()) == null
                  ? 'Escribe cuánto debe valer.'
                  : _diferencia == 0
                      ? 'Ya vale eso.'
                      : null,
            ),
            const SizedBox(height: 8),
            CampoMotivo(controller: _motivo, ejemplo: 'Ej: se cobró un jugo de más'),
            avisoDeEnvio(),
            BotonGuardar(texto: 'Guardar', guardando: enviando, onPressed: _guardar),
          ],
        ),
      );
}
