import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';
import '../../../../shared/menu_acciones.dart';
import '../../../orders/models/mesa.dart';

/// Una mesa para quien las administra: si se usa, cómo está su QR y lo que se puede hacer con ella.
class MesaCard extends StatelessWidget {
  const MesaCard({
    super.key,
    required this.mesa,
    required this.onVerQr,
    required this.onEditar,
    required this.onAlternar,
    required this.onCambiarQr,
    required this.onEliminar,
  });

  final Mesa mesa;
  final VoidCallback onVerQr;
  final VoidCallback onEditar;
  final VoidCallback onAlternar;
  final VoidCallback onCambiarQr;
  final VoidCallback onEliminar;

  /// En palabras: si la mesa se usa, y si el QR está abierto para los clientes.
  (String, Color, Color) get _estado {
    if (!mesa.activo) return ('Fuera de uso', const Color(0xFF64748B), const Color(0xFFCBD5E1));
    final qr = mesa.qrActivo;
    if (qr == null) return ('QR bloqueado', const Color(0xFF475569), const Color(0xFF64748B));
    return ('QR activo · ${qr.personas} de ${qr.cupo} personas', const Color(0xFF4338CA), AppColors.kBlue);
  }

  @override
  Widget build(BuildContext context) {
    final (texto, color, punto) = _estado;
    final motivo = mesa.ocupada ? 'Tiene una cuenta abierta' : null;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.kCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(children: [
            Expanded(
              child: Text(mesa.nombre,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, height: 1.2, color: AppColors.kTextPrimary)),
            ),
            Transform.translate(
              offset: const Offset(12, 0),
              child: MenuAcciones(etiqueta: 'Más opciones de ${mesa.nombre}', acciones: [
                AccionMenu(Icons.edit_outlined, 'Editar', onEditar),
                AccionMenu(Icons.power_settings_new, mesa.activo ? 'Dejar de usar' : 'Volver a usar', onAlternar,
                    motivo: mesa.activo ? motivo : null),
                AccionMenu(Icons.refresh, 'Cambiar QR', onCambiarQr),
                AccionMenu(Icons.delete_outline, 'Eliminar', onEliminar, peligro: true, motivo: motivo),
              ]),
            ),
          ]),
          Row(children: [
            const Icon(Icons.people_outline, size: 16, color: Color(0xFF475569)),
            const SizedBox(width: 6),
            Flexible(
              child: Text(mesa.capacidad == null ? 'Sin capacidad definida' : '${mesa.capacidad} personas',
                  style: const TextStyle(fontSize: 14, color: Color(0xFF475569))),
            ),
          ]),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: punto, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Flexible(
                child: Text(mesa.ocupada ? '$texto · cuenta abierta' : texto,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: color)),
              ),
            ]),
          ),
          OutlinedButton.icon(
            onPressed: onVerQr,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
              foregroundColor: const Color(0xFF1E293B),
              side: const BorderSide(color: Color(0xFFCBD5E1)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.qr_code, size: 18),
            label: const Text('Ver QR'),
          ),
        ],
      ),
    );
  }
}
