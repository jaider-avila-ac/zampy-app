import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';
import '../../../orders/models/mesa.dart';
import 'personas_mesa.dart';

/// Lo que se puede hacer con el QR de una mesa.
class AccionesQr {
  const AccionesQr({required this.ocupada, required this.onActivar, required this.onBloquear, required this.onCupo});

  final String? ocupada; // código de la mesa que se está activando o bloqueando
  final ValueChanged<Mesa> onActivar;
  final ValueChanged<Mesa> onBloquear;
  final ValueChanged<Mesa> onCupo;
}

/// El QR de la mesa elegida: activarlo con un toque; activo, ver quiénes entraron, cambiar los puestos o bloquearlo.
class QrMesa extends StatefulWidget {
  const QrMesa({super.key, required this.menu, required this.mesa, required this.acciones});

  final String menu;
  final Mesa mesa;
  final AccionesQr acciones;

  @override
  State<QrMesa> createState() => _QrMesaState();
}

class _QrMesaState extends State<QrMesa> {
  bool _abierto = false;

  static final _boton = OutlinedButton.styleFrom(
    minimumSize: const Size(0, 44),
    padding: const EdgeInsets.symmetric(horizontal: 12),
    foregroundColor: AppColors.kTextPrimary,
    side: const BorderSide(color: Color(0xFFCBD5E1)),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  );

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: AppColors.kCardBorder))),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: widget.mesa.qrActivo == null ? _bloqueado() : _activo(widget.mesa.qrActivo!),
      );

  Widget _bloqueado() {
    final ocupada = widget.acciones.ocupada == widget.mesa.codigo;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        const Icon(Icons.lock_outline, size: 17, color: Color(0xFF475569)),
        const SizedBox(width: 8),
        const Expanded(child: Text('QR bloqueado', style: TextStyle(fontSize: 14, color: Color(0xFF475569)))),
        OutlinedButton.icon(
          onPressed: ocupada ? null : () => widget.acciones.onActivar(widget.mesa),
          style: _boton,
          icon: const Icon(Icons.qr_code, size: 18),
          label: const Text('Activar QR'),
        ),
      ]),
    );
  }

  Widget _activo(QrActivo qr) {
    const color = Color(0xFF4338CA);
    final ocupada = widget.acciones.ocupada == widget.mesa.codigo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () => setState(() => _abierto = !_abierto),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 50),
            child: Row(children: [
              const Icon(Icons.qr_code, size: 18, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text('QR activo · ${qr.personas} de ${qr.cupo} personas',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
              ),
              Icon(_abierto ? Icons.expand_less : Icons.expand_more, color: color),
            ]),
          ),
        ),
        if (_abierto) ...[
          ConstrainedBox(
            // con muchas personas la lista se desplaza y los pedidos siguen a la vista
            constraints: const BoxConstraints(maxHeight: 200),
            child: SingleChildScrollView(child: PersonasMesa(menu: widget.menu, mesa: widget.mesa.codigo)),
          ),
          const SizedBox(height: 4),
          Wrap(spacing: 8, runSpacing: 8, children: [
            OutlinedButton.icon(
              onPressed: () => widget.acciones.onCupo(widget.mesa),
              style: _boton,
              icon: const Icon(Icons.person_add_alt, size: 18),
              label: const Text('Cambiar puestos'),
            ),
            OutlinedButton.icon(
              onPressed: ocupada ? null : () => widget.acciones.onBloquear(widget.mesa),
              style: _boton,
              icon: const Icon(Icons.lock_outline, size: 18),
              label: const Text('Bloquear QR'),
            ),
          ]),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
