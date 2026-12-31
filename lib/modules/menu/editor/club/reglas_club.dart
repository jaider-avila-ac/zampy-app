import 'package:flutter/material.dart';

import '../../../../shared/accion.dart';
import '../../../../shared/app_colors.dart';
import '../../../../shared/borrador.dart';
import '../../../club/models/club.dart';
import '../../../orders/components/comun/hoja_formulario.dart';
import '../shared/seccion_tarjeta.dart';
import 'use_club_menu.dart';

/// Encender el club y decidir cuánto se gana, cuánto duran los puntos y desde qué compra se puede pedir un premio.
class ReglasClub extends StatefulWidget {
  const ReglasClub({super.key, required this.ctrl});

  final UseClubMenu ctrl;

  @override
  State<ReglasClub> createState() => _ReglasClubState();
}

class _ReglasClubState extends State<ReglasClub> with Accion, ConBorrador {
  Club get _club => widget.ctrl.club!;
  late final _pesos = TextEditingController(text: '${_club.pesosPorPunto}');
  late final _minima = TextEditingController(text: '${_club.compraMinima}');
  late int _meses = _club.mesesVigencia;

  @override
  String get claveBorrador => 'club-${widget.ctrl.menu}';
  @override
  Map<String, TextEditingController> get textosBorrador => {'pesos': _pesos, 'minima': _minima};
  @override
  Map<String, dynamic> otrosBorrador() => {'meses': _meses};
  @override
  void aplicarBorrador(Map<String, dynamic> datos) => _meses = datos['meses'] as int? ?? _meses;

  int get _pesosNuevos => int.tryParse(_pesos.text) ?? 0;
  int get _minimaNueva => int.tryParse(_minima.text) ?? 0;
  bool get _cambio => _pesosNuevos != _club.pesosPorPunto || _minimaNueva != _club.compraMinima || _meses != _club.mesesVigencia;

  Future<void> _guardar() async {
    final listo = await intentar(
        () => widget.ctrl.guardar(pesosPorPunto: _pesosNuevos, mesesVigencia: _meses, compraMinima: _minimaNueva));
    if (listo) borradorGuardado();
  }

  @override
  void dispose() {
    _pesos.dispose();
    _minima.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activo = _club.activo;
    return SeccionTarjeta(children: [
      SwitchListTile(
        value: activo,
        onChanged: enviando ? null : (v) => intentar(() => widget.ctrl.guardar(activo: v)),
        contentPadding: EdgeInsets.zero,
        title: Text(activo ? 'Club activo' : 'Club apagado', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        subtitle: Text(
            activo ? 'Tus clientes lo ven en el menú y pueden unirse.' : 'Tus clientes no lo ven. Crea un premio y actívalo.',
            style: const TextStyle(fontSize: 12, color: AppColors.kTextSecondary)),
      ),
      const SizedBox(height: 8),
      const Etiqueta('Un punto por cada'),
      CampoPesos(controller: _pesos, validator: (_) => null, onChanged: (_) => setState(() {})),
      const SizedBox(height: 12),
      const Etiqueta('Se pierden sin comprar en'),
      DropdownButtonFormField<int>(
        initialValue: _meses,
        decoration: decoracionCampo(),
        items: [
          for (final m in ({3, 6, 12, 24, _club.mesesVigencia}.toList()..sort())) DropdownMenuItem(value: m, child: Text('$m meses')),
        ],
        onChanged: (v) => setState(() => _meses = v ?? _meses),
      ),
      const SizedBox(height: 12),
      const Etiqueta('Compra mínima para pedir un premio'),
      CampoPesos(
        controller: _minima,
        validator: (_) => null,
        onChanged: (_) => setState(() {}),
        ayuda: 'Lo que debe comprar en ese mismo pedido. En \$0 sirve cualquier compra.',
      ),
      avisoDeAccion(),
      if (_cambio) ...[
        const SizedBox(height: 12),
        BotonGuardar(
          texto: 'Guardar',
          guardando: enviando,
          onPressed: _guardar,
        ),
      ],
    ]);
  }
}
