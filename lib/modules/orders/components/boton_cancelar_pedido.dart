import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../../../shared/cada_tanto.dart';

/// Cancelar un pedido recién hecho: muestra cuánto tiempo queda y desaparece cuando se acaba. [hasta] sale de los
/// segundos que da el servidor (equivale a BotonCancelarPedido.jsx).
class BotonCancelarPedido extends StatefulWidget {
  const BotonCancelarPedido({super.key, required this.hasta, required this.cancelando, required this.onPressed});

  final DateTime hasta;
  final bool cancelando;
  final VoidCallback onPressed;

  @override
  State<BotonCancelarPedido> createState() => _BotonCancelarPedidoState();
}

class _BotonCancelarPedidoState extends State<BotonCancelarPedido> {
  late final CadaTanto _reloj;

  @override
  void initState() {
    super.initState();
    _reloj = CadaTanto(const Duration(seconds: 1), () => setState(() {}));
  }

  @override
  void dispose() {
    _reloj.cerrar();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quedan = (widget.hasta.difference(DateTime.now()).inMilliseconds / 1000).ceil();
    if (quedan <= 0) return const SizedBox.shrink();
    return OutlinedButton(
      onPressed: widget.cancelando ? null : widget.onPressed,
      style: OutlinedButton.styleFrom(foregroundColor: AppColors.kTextPrimary, side: const BorderSide(color: Color(0xFFCBD5E1))),
      child: Text(widget.cancelando
          ? 'Cancelando…'
          : 'Cancelar ${quedan ~/ 60}:${(quedan % 60).toString().padLeft(2, '0')}'),
    );
  }
}
