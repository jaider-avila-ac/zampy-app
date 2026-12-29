import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import '../../orders/components/comun/estados_lista.dart';
import '../../orders/models/mesa.dart';
import 'mesa_card.dart';

/// La cuadrícula de mesas del mesero; caben tantas columnas como permita su espacio.
class MesasGrid extends StatelessWidget {
  const MesasGrid({
    super.key,
    required this.mesas,
    this.error,
    required this.elegida,
    required this.activando,
    required this.pideAcceso,
    required this.onElegir,
    required this.onActivar,
    required this.onRecargar,
  });

  final List<Mesa> mesas;
  final String? error;
  final String? elegida;
  final String? activando;
  final bool Function(Mesa) pideAcceso;
  final ValueChanged<Mesa> onElegir;
  final ValueChanged<Mesa> onActivar;
  final Future<void> Function() onRecargar;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
        onRefresh: onRecargar,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            if (error != null) ...[
              ErrorLista(error!),
              Center(child: TextButton(onPressed: onRecargar, child: const Text('Reintentar'))),
            ] else if (mesas.isEmpty)
              const ListaVacia(
                icono: Icons.table_restaurant_outlined,
                texto: 'Todavía no hay mesas\nEl dueño del negocio las crea en Cocina, mesas y pedidos.',
              )
            else
              LayoutBuilder(
                builder: (_, medidas) => AlignedGridView.extent(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  maxCrossAxisExtent: medidas.maxWidth < 600 ? 200 : 240,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  itemCount: mesas.length,
                  itemBuilder: (_, i) {
                    final m = mesas[i];
                    return MesaCard(
                      key: ValueKey(m.codigo),
                      mesa: m,
                      elegida: m.codigo == elegida,
                      pideAcceso: pideAcceso(m),
                      activando: m.codigo == activando,
                      onElegir: () => onElegir(m),
                      onActivar: () => onActivar(m),
                    );
                  },
                ),
              ),
          ],
        ),
      );
}
