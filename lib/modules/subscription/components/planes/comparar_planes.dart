import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';
import '../../utils/plan_vista.dart';

/// Los planes lado a lado, con la columna del elegido resaltada.
class CompararPlanes extends StatelessWidget {
  const CompararPlanes({super.key, required this.planes, required this.elegido});

  final List<PlanVista> planes;
  final PlanVista? elegido;

  static const _linea = BorderSide(color: AppColors.kCardBorder);

  Widget _celda(Widget hijo, {bool elegida = false, bool primera = false}) => Container(
        constraints: const BoxConstraints(minHeight: 46),
        alignment: primera ? Alignment.centerLeft : Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          border: elegida ? const Border.symmetric(vertical: BorderSide(color: AppColors.kBlue, width: 2)) : null,
        ),
        child: hijo,
      );

  Widget _valor(Object v, bool elegida) {
    final color = elegida ? AppColors.kBlue : AppColors.kTextPrimary;
    if (v == true) return Icon(Icons.check, size: 20, color: color, semanticLabel: 'Sí');
    if (v == false || v == 0) {
      return const Icon(Icons.remove, size: 16, color: AppColors.kTextMuted, semanticLabel: 'No');
    }
    return Text('$v', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: color));
  }

  @override
  Widget build(BuildContext context) {
    final valores = [for (final p in planes) p.comparables];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Compara los planes',
          style: TextStyle(fontSize: 20, letterSpacing: -0.3, fontWeight: FontWeight.w900, color: AppColors.kTextPrimary)),
      const SizedBox(height: 12),
      Table(
        columnWidths: const {0: FlexColumnWidth(1.5)},
        defaultVerticalAlignment: TableCellVerticalAlignment.intrinsicHeight,
        border: const TableBorder(horizontalInside: _linea),
        children: [
          TableRow(children: [
            const SizedBox.shrink(),
            for (final p in planes)
              Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 10),
                decoration: BoxDecoration(
                  color: p == elegido ? AppColors.kBlue : null,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(p.nombre,
                      style: TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w800, color: p == elegido ? Colors.white : AppColors.kTextPrimary)),
                ),
              ),
          ]),
          for (final fila in valores.first.keys)
            TableRow(children: [
              _celda(Text(fila, style: const TextStyle(fontSize: 14, color: AppColors.kTextSecondary)), primera: true),
              for (final (i, p) in planes.indexed) _celda(_valor(valores[i][fila]!, p == elegido), elegida: p == elegido),
            ]),
        ],
      ),
    ]);
  }
}
