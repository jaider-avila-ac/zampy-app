import 'package:flutter/material.dart';

import '../../../../services/pedido_service.dart';
import '../../../../shared/contador.dart';
import '../../../orders/components/comun/envio.dart';
import '../../../orders/components/comun/hoja_formulario.dart';
import '../../../orders/models/cuenta_mesa.dart';

/// Algo que no está en el menú: el mesero escribe qué es y cuánto vale. Va a la cuenta y a la cocina.
class FueraDelMenuSheet extends StatefulWidget {
  const FueraDelMenuSheet({super.key, required this.mesaNombre, required this.onAgregar});

  final String mesaNombre;
  final EnviarItems onAgregar;

  @override
  State<FueraDelMenuSheet> createState() => _FueraDelMenuSheetState();
}

class _FueraDelMenuSheetState extends State<FueraDelMenuSheet> with Envio {
  static const _maximo = 1000000; // el mismo tope del servidor

  final _form = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _precio = TextEditingController();
  final _nota = TextEditingController();
  final _requestId = PedidoService.nuevoRequestId('ronda');
  int _cantidad = 1;

  @override
  void dispose() {
    _nombre.dispose();
    _precio.dispose();
    _nota.dispose();
    super.dispose();
  }

  void _agregar() {
    if (!_form.currentState!.validate()) return;
    final nota = _nota.text.trim();
    enviar(() => widget.onAgregar(_requestId, [
          {
            'quantity': _cantidad,
            'fueraDelMenu': {'nombre': _nombre.text.trim(), 'precio': int.parse(_precio.text)},
            if (nota.isNotEmpty) 'note': nota,
          },
        ]));
  }

  @override
  Widget build(BuildContext context) => Form(
        key: _form,
        child: HojaFormulario(
          titulo: 'Fuera del menú · ${widget.mesaNombre}',
          children: [
            const Etiqueta('¿Qué es?'),
            TextFormField(
              controller: _nombre,
              autofocus: true,
              maxLength: 80,
              textCapitalization: TextCapitalization.sentences,
              decoration: decoracionCampo(hint: 'Ej: porción de ensalada').copyWith(counterText: ''),
              validator: (v) => (v ?? '').trim().isEmpty ? 'Escribe qué es.' : null,
            ),
            const SizedBox(height: 8),
            const Etiqueta('Precio de cada uno'),
            CampoPesos(
              controller: _precio,
              ayuda: 'Escribe 0 si no se cobra',
              validator: (v) {
                final n = int.tryParse(v ?? '');
                if (n == null) return 'Escribe el precio, o 0 si no se cobra.';
                return n > _maximo ? r'No puede pasar de $1.000.000.' : null;
              },
            ),
            const SizedBox(height: 12),
            Row(children: [
              const Expanded(child: Text('Cantidad', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
              Contador(etiqueta: 'Cantidad', valor: _cantidad, onCambiar: (v) => setState(() => _cantidad = v)),
            ]),
            const SizedBox(height: 8),
            CampoNota(controller: _nota, ejemplo: 'Ej: sin sal'),
            avisoDeEnvio(),
            BotonGuardar(texto: 'Agregar a la cuenta', guardando: enviando, onPressed: _agregar),
          ],
        ),
      );
}
