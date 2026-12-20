import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../editor_models.dart';

// Equivalente al aviso de PlanBadgeBar.jsx en React.

/// Aviso de cupo de productos lleno o superado. Si el plan todavía tiene espacio (o es la prueba gratis) no dibuja nada.
class LimiteProductosCard extends StatelessWidget {
  const LimiteProductosCard({super.key, required this.menu});

  final LiveMenu menu;

  @override
  Widget build(BuildContext context) {
    final sub = menu.subscription;
    final limite = sub.limiteProductosTotal;
    if (sub.estado.isEmpty || sub.puedeCrearProducto || sub.tipoPlan == 'trial' || limite == null) {
      return const SizedBox.shrink();
    }
    final total = menu.products.length;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFF0F172A), borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  total > limite ? 'Límite de productos superado' : 'Límite de productos alcanzado',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
                ),
                const SizedBox(height: 2),
                Text(
                  'Tienes $total productos y tu plan permite $limite.',
                  style: const TextStyle(fontSize: 12, color: Color(0xFFCBD5E1)),
                ),
              ],
            ),
          ),
          // el plan lo elige y lo paga solo el dueño
          if (menu.esPropio)
            TextButton(
              onPressed: () => context.push('/menus/${menu.codigo}/planes'),
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: const Text('Actualizar plan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
    );
  }
}
