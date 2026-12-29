import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../../orders/hooks/pagina_cursor.dart' show mensaje;

/// El botón de una pantalla de entrada: evita el doble toque y muestra el error debajo sin quitarlo.
class AccionPantalla extends StatefulWidget {
  const AccionPantalla({super.key, required this.texto, required this.accion, this.icono, this.activo = true});

  final String texto;
  final IconData? icono;
  final bool activo;
  final Future<void> Function() accion;

  @override
  State<AccionPantalla> createState() => _AccionPantallaState();
}

class _AccionPantallaState extends State<AccionPantalla> {
  bool _enviando = false;
  String? _error;

  Future<void> _tocar() async {
    if (_enviando) return;
    setState(() {
      _enviando = true;
      _error = null;
    });
    try {
      await widget.accion();
    } catch (e) {
      if (mounted) setState(() => _error = mensaje(e, 'No se pudo. Intenta de nuevo.'));
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.icon(
            onPressed: _enviando || !widget.activo ? null : _tocar,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 48),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: _enviando
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : widget.icono == null
                    ? null
                    : Icon(widget.icono, size: 18),
            label: Text(widget.texto),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.kRed)),
          ],
        ],
      );
}
