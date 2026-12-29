import 'package:flutter/material.dart';

import '../../../../services/pedido_service.dart';
import '../../models/cuenta_mesa.dart';
import '../../models/pago_nuevo.dart';
import '../../utils/formato.dart';
import '../comun/envio.dart';
import '../comun/hoja_formulario.dart';

const _medios = {'EFECTIVO': 'Efectivo', 'TARJETA': 'Tarjeta', 'TRANSFERENCIA': 'Transferencia', 'OTRO': 'Otro'};

/// Anotar un pago de la cuenta (sugiere lo que falta) o una devolución si se pagó de más. Solo queda registrado: la app
/// no cobra. Se crea al abrir, así el requestId (evita duplicar si se reintenta) arranca nuevo. [onGuardar] lanza si falla.
class PagoCuentaSheet extends StatefulWidget {
  const PagoCuentaSheet({super.key, required this.cuenta, required this.onGuardar});

  final CuentaMesa cuenta;
  final Future<void> Function(PagoNuevo pago) onGuardar;

  @override
  State<PagoCuentaSheet> createState() => _PagoCuentaSheetState();
}

class _PagoCuentaSheetState extends State<PagoCuentaSheet> with Envio {
  final _form = GlobalKey<FormState>();
  late final num _saldo = widget.cuenta.saldoPendiente;
  late final num _tope = _saldo.abs();
  late final _valor = TextEditingController(text: _tope % 1 == 0 ? '${_tope.toInt()}' : '$_tope');
  final _motivo = TextEditingController();
  final _requestId = PedidoService.nuevoRequestId('pago');
  String _medio = 'EFECTIVO';

  bool get _devolucion => _saldo < 0;

  @override
  void dispose() {
    _valor.dispose();
    _motivo.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_form.currentState!.validate()) return;
    final motivo = _motivo.text.trim();
    enviar(() => widget.onGuardar(PagoNuevo(
          requestId: _requestId,
          devolucion: _devolucion,
          medio: _medio,
          valor: num.parse(_valor.text.trim()),
          motivo: motivo.isEmpty ? null : motivo,
        )));
  }

  @override
  Widget build(BuildContext context) => Form(
        key: _form,
        child: HojaFormulario(
          titulo: _devolucion ? 'Registrar devolución' : 'Registrar pago',
          subtitulo: '${_devolucion ? 'Hay que devolver' : 'Falta por pagar'} ${precio(_tope)}',
          children: [
            const Etiqueta('Valor'),
            CampoPesos(
              controller: _valor,
              validator: (v) {
                final n = num.tryParse((v ?? '').trim());
                if (n == null || n <= 0) return 'Escribe un valor mayor que 0.';
                return n > _tope ? 'No puede ser más de ${precio(_tope)}.' : null;
              },
            ),
            const SizedBox(height: 8),
            const Etiqueta('¿Cómo pagó?'),
            DropdownButtonFormField<String>(
              initialValue: _medio,
              decoration: decoracionCampo(),
              items: [for (final e in _medios.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
              onChanged: (v) => setState(() => _medio = v ?? _medio),
            ),
            if (_devolucion) ...[const SizedBox(height: 8), CampoMotivo(controller: _motivo)],
            avisoDeEnvio(),
            BotonGuardar(texto: 'Guardar', guardando: enviando, onPressed: _guardar),
          ],
        ),
      );
}
