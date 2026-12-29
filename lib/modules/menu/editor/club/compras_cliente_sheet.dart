import 'package:flutter/material.dart';

import '../../../../services/club_service.dart';
import '../../../../shared/accion.dart';
import '../../../../shared/app_colors.dart';
import '../../../../shared/confirmar_dialog.dart';
import '../../../club/models/club.dart' show textoPuntos;
import '../../../orders/components/comun/estados_lista.dart';
import '../../../orders/components/comun/hoja_formulario.dart';
import '../../../orders/hooks/pagina_cursor.dart' show mensaje;
import '../../../orders/utils/formato.dart';
import 'cliente_club.dart';

/// De qué compras salieron los puntos de un cliente. Si una no fue de verdad, se anulan los suyos.
class ComprasClienteSheet extends StatefulWidget {
  const ComprasClienteSheet({super.key, required this.menu, required this.cliente, required this.onAnulado});

  final String menu;
  final ClienteClub cliente;
  final Future<void> Function() onAnulado;

  @override
  State<ComprasClienteSheet> createState() => _ComprasClienteSheetState();
}

class _ComprasClienteSheetState extends State<ComprasClienteSheet> with Accion {
  List<CompraClub>? _compras;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final lista = (await ClubService.compras(widget.menu, widget.cliente.codigo)).map(CompraClub.fromJson).toList();
      if (mounted) setState(() => _compras = lista);
    } catch (e) {
      if (mounted) setState(() => _error = mensaje(e, 'No se pudieron cargar las compras.'));
    }
  }

  Future<void> _anular(CompraClub c) async {
    final aviso = Confirmacion(
        '¿Anular ${textoPuntos(c.puntos)}?',
        'Úsalo si la compra no se hizo o devolviste el dinero. No se puede deshacer. Si ya los cambió por un premio, se le '
            'descuentan de los próximos.',
        'Sí, anular',
        peligro: true);
    if (!await confirmar(context, aviso, cancelar: 'No, volver') || !mounted) return;
    final listo = await intentar(() => ClubService.anularPuntos(widget.menu, widget.cliente.codigo, c.codigo));
    if (!listo) return;
    await _cargar();
    await widget.onAnulado();
  }

  @override
  Widget build(BuildContext context) {
    final compras = _compras;
    return HojaFormulario(
      titulo: 'Compras de ${widget.cliente.nombre}',
      children: [
        avisoDeAccion(),
        if (_error != null)
          ErrorLista(_error!)
        else if (compras == null)
          const CargandoLista()
        else if (compras.isEmpty)
          const ListaVacia(icono: Icons.receipt_long_outlined, texto: 'Todavía no ha ganado puntos.')
        else
          for (final (i, c) in compras.indexed) ...[
            if (i > 0) const Divider(height: 1, color: Color(0xFFF1F5F9)),
            _fila(c),
          ],
      ],
    );
  }

  Widget _fila(CompraClub c) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(c.mesa ?? 'Domicilio #${c.codigo}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.kTextPrimary)),
              Text(fechaHora(c.fecha), style: const TextStyle(fontSize: 12, color: AppColors.kTextSecondary)),
              Text(textoPuntos(c.puntos),
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: c.anulada ? const Color(0xFF64748B) : AppColors.kBlue,
                      decoration: c.anulada ? TextDecoration.lineThrough : null)),
            ]),
          ),
          const SizedBox(width: 12),
          if (c.anulada)
            const Text('Anulados', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF475569)))
          else
            OutlinedButton(
              onPressed: enviando ? null : () => _anular(c),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 44),
                foregroundColor: AppColors.kRed,
                side: const BorderSide(color: Color(0xFFCBD5E1)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Anular'),
            ),
        ]),
      );
}
