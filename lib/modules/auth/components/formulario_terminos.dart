import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import 'casilla_terminos.dart';

/// Pide aceptar los Términos y, con la casilla marcada, hace [onAceptar] (equivale a FormularioTerminos.jsx).
class FormularioTerminos extends StatefulWidget {
  const FormularioTerminos({
    super.key,
    required this.titulo,
    required this.texto,
    required this.boton,
    required this.onAceptar,
    required this.salida,
    required this.onSalir,
  });

  final String titulo;
  final String texto;
  final String boton;
  final Future<void> Function() onAceptar;

  /// Lo que puede hacer quien no los acepta.
  final String salida;
  final VoidCallback onSalir;

  @override
  State<FormularioTerminos> createState() => _FormularioTerminosState();
}

class _FormularioTerminosState extends State<FormularioTerminos> {
  bool _marcada = false;
  bool _falta = false;
  bool _enviando = false;
  String _error = '';

  Future<void> _aceptar() async {
    if (!_marcada) return setState(() => _falta = true);
    setState(() {
      _enviando = true;
      _error = '';
    });
    try {
      await widget.onAceptar();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
    if (mounted) setState(() => _enviando = false);
  }

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.titulo,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.kTextPrimary),
          ),
          const SizedBox(height: 6),
          Text(widget.texto, style: const TextStyle(fontSize: 14, height: 1.45, color: AppColors.kTextSecondary)),
          const SizedBox(height: 12),
          CasillaTerminos(
            marcada: _marcada,
            falta: _falta,
            onCambiar: (v) => setState(() {
              _marcada = v;
              _falta = false;
            }),
          ),
          if (_error.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(_error, style: const TextStyle(fontSize: 13, color: AppColors.kRed)),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _enviando ? null : _aceptar,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.kBlue,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(widget.boton, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: _enviando ? null : widget.onSalir,
            child: Text(widget.salida, style: const TextStyle(color: AppColors.kTextSecondary)),
          ),
        ],
      );
}
