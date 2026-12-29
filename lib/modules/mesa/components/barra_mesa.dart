import 'package:flutter/material.dart' hide MenuTheme;

import '../../menu/public/models/public_menu_model.dart';
import '../../orders/utils/formato.dart';

/// Abajo, siempre a mano: la cuenta de la mesa y, si ya eligió algo, su pedido por enviar. [totalCuenta] null = la mesa
/// no ha pedido nada.
class BarraMesa extends StatelessWidget {
  const BarraMesa({
    super.key,
    required this.theme,
    required this.totalCuenta,
    required this.cantidad,
    required this.totalPedido,
    required this.onCuenta,
    required this.onPedido,
  });

  final MenuTheme theme;
  final num? totalCuenta;
  final int cantidad;
  final num totalPedido;
  final VoidCallback onCuenta;
  final VoidCallback onPedido;

  @override
  Widget build(BuildContext context) {
    final t = theme;
    if (totalCuenta == null && cantidad == 0) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(12),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: t.surface, border: Border(top: BorderSide(color: t.border))),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 512),
        child: Row(children: [
          if (totalCuenta != null)
            Expanded(child: _Boton(theme: t, titulo: 'La cuenta', valor: totalCuenta!, onPressed: onCuenta)),
          if (totalCuenta != null && cantidad > 0) const SizedBox(width: 8),
          if (cantidad > 0)
            Expanded(
              child: _Boton(theme: t, titulo: 'Enviar pedido ($cantidad)', valor: totalPedido, principal: true, onPressed: onPedido),
            ),
        ]),
      ),
    );
  }
}

class _Boton extends StatelessWidget {
  const _Boton({required this.theme, required this.titulo, required this.valor, required this.onPressed, this.principal = false});

  final MenuTheme theme;
  final String titulo;
  final num valor;
  final bool principal;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          backgroundColor: principal ? theme.primary : theme.surfaceAlt,
          foregroundColor: principal ? Colors.white : theme.text,
          side: principal ? null : BorderSide(color: theme.border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(theme.buttonRadius.clamp(0, 24))),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(titulo, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          Text(precio(valor), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
        ]),
      );
}
