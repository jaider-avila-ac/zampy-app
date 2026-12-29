import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../../orders/utils/formato.dart';
import '../models/pedido_cocina.dart';
import '../utils/columnas.dart';
import 'item_cocina_fila.dart';

/// Lo que se puede hacer con un pedido del tablero.
class AccionesTablero {
  const AccionesTablero({required this.moviendo, required this.onMover, required this.onAbrir, required this.onEntregar});

  final String? moviendo; // código del que se está guardando
  final void Function(PedidoCocina pedido, String estado) onMover;
  final ValueChanged<PedidoCocina> onAbrir;
  final ValueChanged<PedidoCocina> onEntregar;
}

/// Un pedido del tablero: de quién es, hace cuánto llegó, qué lleva y un solo botón para pasarlo al siguiente paso. Al
/// tocar el encabezado se contrae o se despliega lo que lleva; la columna dice cómo empieza.
/// Con pedido.entrega (domicilios, dueño y editores) también se ve a dónde va y se entrega desde aquí.
class PedidoCocinaCard extends StatefulWidget {
  const PedidoCocinaCard({super.key, required this.pedido, required this.columna, required this.ahora, required this.acciones});

  final PedidoCocina pedido;
  final ColumnaTablero columna;
  final DateTime ahora;
  final AccionesTablero acciones;

  @override
  State<PedidoCocinaCard> createState() => _PedidoCocinaCardState();
}

class _PedidoCocinaCardState extends State<PedidoCocinaCard> {
  late bool _desplegado = widget.columna.desplegados;

  @override
  Widget build(BuildContext context) {
    final p = widget.pedido;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.kCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Encabezado(
            pedido: p,
            ahora: widget.ahora,
            desplegado: _desplegado,
            onTap: () => setState(() => _desplegado = !_desplegado),
          ),
          if (p.nota != null)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: AppColors.kTextPrimary, borderRadius: BorderRadius.circular(8)),
              child: Text('Nota: ${p.nota}',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          if (_desplegado) ...[
            for (var i = 0; i < p.items.length; i++) ...[
              if (i > 0) const Divider(height: 1, color: Color(0xFFF1F5F9)),
              ItemCocinaFila(item: p.items[i]),
            ],
            // con un solo plato el total sería repetir su precio
            if (p.items.length > 1) _Total(p.total),
          ] else
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                p.items.map((i) => '${i.cantidad} × ${i.nombre}').join(', '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
              ),
            ),
          _Botones(pedido: p, columna: widget.columna, acciones: widget.acciones),
        ],
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado({required this.pedido, required this.ahora, required this.desplegado, required this.onTap});

  final PedidoCocina pedido;
  final DateTime ahora;
  final bool desplegado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (:texto, :demorado) = espera(pedido.creadoEn, ahora);
    final quien = [
      ?pedido.persona,
      if (pedido.cuenta != null) 'Cuenta: ${pedido.cuenta}',
      if (pedido.entrega?.repartidorNombre != null) 'Lo lleva ${pedido.entrega!.repartidorNombre}',
    ].join(' · ');
    final colorEspera = demorado ? AppColors.kTextPrimary : const Color(0xFF334155);

    return Semantics(
      button: true,
      expanded: desplegado,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (pedido.esDomicilio)
                const Padding(
                  padding: EdgeInsets.only(top: 2, right: 8),
                  child: Icon(Icons.delivery_dining_outlined, size: 20, color: AppColors.kBlue),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // en una columna angosta la espera pasa debajo del título
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(pedido.titulo,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, height: 1.2, color: AppColors.kTextPrimary)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: demorado ? const Color(0xFFFCD34D) : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.schedule, size: 12, color: colorEspera),
                            const SizedBox(width: 4),
                            Flexible(child: Text(texto, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: colorEspera))),
                          ]),
                        ),
                      ],
                    ),
                    if (quien.isNotEmpty) Text(quien, style: const TextStyle(fontSize: 14, color: AppColors.kTextSecondary)),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(desplegado ? Icons.expand_less : Icons.expand_more, size: 22, color: const Color(0xFF64748B)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total(this.total);

  final num total;

  @override
  Widget build(BuildContext context) {
    const estilo = TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.kTextPrimary);
    return Container(
      padding: const EdgeInsets.only(top: 8),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.kCardBorder))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [const Text('Total', style: estilo), Text(precio(total), style: estilo)],
      ),
    );
  }
}

class _Botones extends StatelessWidget {
  const _Botones({required this.pedido, required this.columna, required this.acciones});

  final PedidoCocina pedido;
  final ColumnaTablero columna;
  final AccionesTablero acciones;

  static const _forma = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10)));
  static const _estilo = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
  static const _alto = Size(0, 44);
  static const _anchoDosBotones = 260.0; // con menos, van uno sobre otro

  @override
  Widget build(BuildContext context) {
    final ocupado = acciones.moviendo != null;
    final guardando = acciones.moviendo == pedido.codigo;
    final conEntrega = pedido.entrega != null;
    Widget icono(IconData i, Color color) => guardando
        ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: color))
        : Icon(i, size: 18);

    Widget principal(String texto, IconData i, VoidCallback onTap) => FilledButton.icon(
            onPressed: ocupado ? null : onTap,
            style: FilledButton.styleFrom(minimumSize: _alto, shape: _forma, textStyle: _estilo),
            icon: icono(i, Colors.white),
            label: Text(texto),
          );

    final siguiente = columna.siguiente;
    final anterior = columna.anterior;
    final fila = [
      if (conEntrega)
        OutlinedButton.icon(
          onPressed: () => acciones.onAbrir(pedido),
          style: OutlinedButton.styleFrom(
            minimumSize: _alto,
            shape: _forma,
            textStyle: _estilo,
            foregroundColor: AppColors.kTextPrimary,
            side: const BorderSide(color: Color(0xFFCBD5E1)),
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          icon: const Icon(Icons.place_outlined, size: 18),
          label: const Text('Entrega'),
        ),
      if (siguiente != null)
        principal(columna.boton!, columna.icono!, () => acciones.onMover(pedido, siguiente))
      else if (conEntrega)
        principal('Entregado', Icons.check, () => acciones.onEntregar(pedido)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (fila.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: LayoutBuilder(
              builder: (context, medidas) => fila.length > 1 && medidas.maxWidth >= _anchoDosBotones
                  ? Row(children: [fila.first, const SizedBox(width: 8), Expanded(child: fila.last)])
                  : Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8, children: fila),
            ),
          ),
        if (anterior != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: TextButton.icon(
              onPressed: ocupado ? null : () => acciones.onMover(pedido, anterior),
              style: TextButton.styleFrom(minimumSize: _alto, shape: _forma, textStyle: _estilo, foregroundColor: AppColors.kTextSecondary),
              icon: icono(Icons.undo, AppColors.kTextSecondary),
              label: const Text('Aún no está listo'),
            ),
          ),
      ],
    );
  }
}
