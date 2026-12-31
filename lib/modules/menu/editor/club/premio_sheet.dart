import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../shared/borrador.dart';
import '../../../club/models/club.dart';
import '../../../orders/components/comun/envio.dart';
import '../../../orders/components/comun/hoja_formulario.dart';
import '../../../orders/utils/formato.dart';
import 'costo_premio.dart';

/// Crear ([premio] null) o cambiar un premio, diciendo de una vez cuánto le cuesta al dueño.
class PremioSheet extends StatefulWidget {
  const PremioSheet({super.key, required this.menu, this.premio, required this.pesosPorPunto, required this.onGuardar});

  final String menu;
  final Premio? premio;
  final int pesosPorPunto;
  final Future<void> Function(String? codigo, {required String nombre, required int valor, required int puntos}) onGuardar;

  @override
  State<PremioSheet> createState() => _PremioSheetState();
}

class _PremioSheetState extends State<PremioSheet> with Envio, ConBorrador {
  late final _nombre = TextEditingController(text: widget.premio?.nombre);
  late final _valor = TextEditingController(text: widget.premio == null ? '' : '${widget.premio!.valor.toInt()}');
  late final _puntos = TextEditingController(text: widget.premio == null ? '' : '${widget.premio!.puntos}');

  @override
  String get claveBorrador => 'premio-${widget.menu}-${widget.premio?.codigo ?? 'nuevo'}';
  @override
  Map<String, TextEditingController> get textosBorrador => {'nombre': _nombre, 'valor': _valor, 'puntos': _puntos};

  int get _pesos => int.tryParse(_valor.text) ?? 0;
  int get _cuantos => int.tryParse(_puntos.text) ?? 0;
  bool get _completo => _nombre.text.trim().isNotEmpty && _pesos > 0 && _cuantos > 0;

  @override
  void dispose() {
    _nombre.dispose();
    _valor.dispose();
    _puntos.dispose();
    super.dispose();
  }

  void _redibujar([String? _]) => setState(() {});

  void _guardar() => enviar(
      () async => widget.onGuardar(widget.premio?.codigo, nombre: _nombre.text.trim(), valor: _pesos, puntos: _cuantos));

  @override
  Widget build(BuildContext context) {
    final costo = costoPremio(valor: _pesos, puntos: _cuantos, pesosPorPunto: widget.pesosPorPunto);
    final sugeridos = puntosSugeridos(_pesos, widget.pesosPorPunto);
    return HojaFormulario(
      titulo: widget.premio == null ? 'Nuevo premio' : 'Cambiar premio',
      children: [
        const Etiqueta('¿Qué le regalas?'),
        TextField(
          controller: _nombre,
          maxLength: 60,
          textCapitalization: TextCapitalization.sentences,
          onChanged: _redibujar,
          decoration: decoracionCampo(hint: 'Ej: Gaseosa personal').copyWith(counterText: ''),
        ),
        const SizedBox(height: 12),
        const Etiqueta('¿Cuánto vale?'),
        CampoPesos(controller: _valor, validator: (_) => null, onChanged: _redibujar, ayuda: 'Tus clientes no ven este valor.'),
        const SizedBox(height: 12),
        const Etiqueta('¿Cuántos puntos cuesta?'),
        TextField(
          controller: _puntos,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(7)],
          onChanged: _redibujar,
          decoration: decoracionCampo(hint: 'Ej: ${sugeridos ?? 150}'),
        ),
        if (sugeridos != null && _puntos.text.isEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => setState(() => _puntos.text = '$sugeridos'),
              style: TextButton.styleFrom(minimumSize: const Size(0, 44), padding: EdgeInsets.zero),
              child: Text('Usar ${numero(sugeridos)} puntos (recomendado)'),
            ),
          ),
        if (costo != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)),
            child: Text(
              'El cliente lo gana después de comprar ${precio(costo.compras)}. Te cuesta el ${porcentaje(costo.parte)} de esas '
              'ventas${costo.parte > 0.1 ? ': es bastante, sube los puntos.' : '.'}',
              style: const TextStyle(fontSize: 14, color: Color(0xFF334155)),
            ),
          ),
        ],
        avisoDeEnvio(),
        BotonGuardar(
          texto: widget.premio == null ? 'Crear premio' : 'Guardar',
          guardando: enviando,
          onPressed: _completo ? _guardar : null,
        ),
      ],
    );
  }
}
