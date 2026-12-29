import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../../../shared/cada_tanto.dart';
import '../models/pedido_cocina.dart';
import '../utils/columnas.dart';
import 'pedido_cocina_card.dart';

/// Las tres columnas a la vez si caben (mide su espacio, no la pantalla); si no, una por pestaña.
class TableroCocina extends StatefulWidget {
  const TableroCocina({super.key, required this.pedidos, required this.acciones});

  final List<PedidoCocina> pedidos;
  final AccionesTablero acciones;

  /// Desde este ancho caben las tres columnas.
  static const anchoColumnas = 640.0;

  @override
  State<TableroCocina> createState() => _TableroCocinaState();
}

class _TableroCocinaState extends State<TableroCocina> {
  ColumnaTablero _elegida = columnasTablero.first;
  late final CadaTanto _reloj; // para contar cuánto lleva esperando cada pedido

  @override
  void initState() {
    super.initState();
    _reloj = CadaTanto(const Duration(seconds: 30), () => setState(() {}));
  }

  @override
  void dispose() {
    _reloj.cerrar();
    super.dispose();
  }

  List<PedidoCocina> _de(ColumnaTablero c) => widget.pedidos.where((p) => p.estado == c.estado).toList();

  Widget _columna(ColumnaTablero c, {required bool conTitulo}) => _Columna(
        key: ValueKey(c.estado),
        columna: c,
        pedidos: _de(c),
        acciones: widget.acciones,
        conTitulo: conTitulo,
      );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, medidas) {
          if (medidas.maxWidth >= TableroCocina.anchoColumnas) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, c) in columnasTablero.indexed) ...[
                  if (i > 0) const SizedBox(width: 16),
                  Expanded(child: _columna(c, conTitulo: true)),
                ],
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Pestanas(
                elegida: _elegida,
                cuantos: (c) => _de(c).length,
                onElegir: (c) => setState(() => _elegida = c),
              ),
              const SizedBox(height: 12),
              Expanded(child: _columna(_elegida, conTitulo: false)),
            ],
          );
        },
      );
}

/// Una columna del tablero, con su propio desplazamiento. En celular las pestañas ya dicen cuál es.
class _Columna extends StatelessWidget {
  const _Columna({super.key, required this.columna, required this.pedidos, required this.acciones, required this.conTitulo});

  final ColumnaTablero columna;
  final List<PedidoCocina> pedidos;
  final AccionesTablero acciones;
  final bool conTitulo;

  @override
  Widget build(BuildContext context) {
    final ahora = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (conTitulo)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Row(children: [
              Expanded(
                child: Text(columna.titulo,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.kTextPrimary)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(color: AppColors.kCardBorder, borderRadius: BorderRadius.circular(20)),
                child: Text('${pedidos.length}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (pedidos.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: Text(columna.vacio,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF64748B))),
                  ),
                for (final p in pedidos)
                  Padding(
                    key: ValueKey(p.codigo),
                    padding: const EdgeInsets.only(bottom: 12),
                    child: PedidoCocinaCard(pedido: p, columna: columna, ahora: ahora, acciones: acciones),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Pestanas extends StatelessWidget {
  const _Pestanas({required this.elegida, required this.cuantos, required this.onElegir});

  final ColumnaTablero elegida;
  final int Function(ColumnaTablero) cuantos;
  final ValueChanged<ColumnaTablero> onElegir;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: AppColors.kCardBorder, borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          for (final c in columnasTablero)
            Expanded(
              child: Semantics(
                selected: c == elegida,
                button: true,
                child: InkWell(
                  onTap: () => onElegir(c),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    height: 44,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: c == elegida ? Colors.white : null,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('${c.titulo} (${cuantos(c)})',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: c == elegida ? AppColors.kBlue : const Color(0xFF334155),
                          )),
                    ),
                  ),
                ),
              ),
            ),
        ]),
      );
}
