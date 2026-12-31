import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../services/mesa_service.dart';
import '../../../../shared/borrador.dart';
import '../../../orders/components/comun/envio.dart';
import '../../../orders/components/comun/hoja_formulario.dart';
import '../../../orders/models/mesa.dart';

/// Crear (mesa null) o editar una mesa. Se crea al abrir, así arranca con los datos de la mesa. Devuelve la mesa
/// guardada.
class MesaFormSheet extends StatefulWidget {
  const MesaFormSheet({super.key, required this.menu, this.mesa});

  final String menu;
  final Mesa? mesa;

  @override
  State<MesaFormSheet> createState() => _MesaFormSheetState();
}

class _MesaFormSheetState extends State<MesaFormSheet> with Envio, ConBorrador {
  final _form = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.mesa?.nombre ?? '');
  late final _capacidad = TextEditingController(text: widget.mesa?.capacidad?.toString() ?? '');

  @override
  String get claveBorrador => 'mesa-${widget.menu}-${widget.mesa?.codigo ?? 'nueva'}';
  @override
  Map<String, TextEditingController> get textosBorrador => {'nombre': _nombre, 'capacidad': _capacidad};

  @override
  void dispose() {
    _nombre.dispose();
    _capacidad.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_form.currentState!.validate()) return;
    final nombre = _nombre.text.trim();
    final capacidad = int.tryParse(_capacidad.text.trim());
    enviar(() async => Mesa.fromJson(widget.mesa == null
        ? await MesaService.crear(widget.menu, nombre: nombre, capacidad: capacidad)
        : await MesaService.actualizar(widget.menu, widget.mesa!.codigo, nombre: nombre, capacidad: capacidad)));
  }

  @override
  Widget build(BuildContext context) => Form(
        key: _form,
        child: HojaFormulario(
          titulo: widget.mesa == null ? 'Nueva mesa' : 'Editar mesa',
          children: [
            const Etiqueta('Nombre'),
            TextFormField(
              controller: _nombre,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: decoracionCampo(hint: 'Mesa 1, VIP, Terraza...'),
              validator: (v) => (v ?? '').trim().isEmpty ? 'Escribe el nombre de la mesa.' : null,
            ),
            const SizedBox(height: 8),
            const Etiqueta('Capacidad (opcional)'),
            TextFormField(
              controller: _capacidad,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
              decoration: decoracionCampo(hint: '4').copyWith(helperText: 'Cuántas personas caben'),
              validator: (v) {
                final n = int.tryParse((v ?? '').trim());
                return n != null && (n < 1 || n > 100) ? 'Debe estar entre 1 y 100 personas.' : null;
              },
            ),
            avisoDeEnvio(),
            BotonGuardar(texto: widget.mesa == null ? 'Crear mesa' : 'Guardar', guardando: enviando, onPressed: _guardar),
          ],
        ),
      );
}
