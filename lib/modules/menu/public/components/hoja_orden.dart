import 'package:flutter/material.dart' hide MenuTheme;

import '../../../orders/hooks/pagina_cursor.dart' show mensaje;
import '../../../orders/utils/formato.dart';
import '../../../orders/utils/order_items.dart';
import '../hooks/orden.dart';
import '../models/public_menu_model.dart';
import 'cart_sheet.dart' show CartItemTile;
import 'hoja_menu.dart';

/// El campo de nota de la orden: cómo se llama, un ejemplo y, si hace falta, qué pasa con lo que se escriba.
typedef NotaOrden = ({String etiqueta, String ejemplo, String? ayuda});

/// Lo que se dice al terminar y la otra salida, además de seguir pidiendo.
typedef ExitoOrden = ({String titulo, String texto, String otra});

/// La orden de una mesa antes de enviarla y la confirmación al terminar (equivale a HojaOrden.jsx). La usan el mesero
/// y el cliente: cada uno dice a dónde va ([onEnviar]) y qué sigue. Se cierra devolviendo true si se eligió la otra
/// salida de [exito].
class HojaOrden extends StatefulWidget {
  const HojaOrden({
    super.key,
    required this.orden,
    required this.theme,
    required this.titulo,
    required this.mesaNombre,
    required this.nota,
    required this.textoEnviar,
    required this.exito,
    required this.onEnviar,
  });

  final Orden orden;
  final MenuTheme theme;
  final String titulo;
  final String mesaNombre;
  final NotaOrden nota;
  final String textoEnviar;
  final ExitoOrden exito;
  final Future<void> Function(PedidoNuevo pedido) onEnviar;

  @override
  State<HojaOrden> createState() => _HojaOrdenState();
}

class _HojaOrdenState extends State<HojaOrden> {
  final _nota = TextEditingController();
  // lo que dice la hoja queda fijo mientras está abierta: tras enviar, el destino del mesero ya es otra cuenta
  late final _campo = widget.nota;
  late final _exito = widget.exito;
  bool _enviando = false;
  bool _enviada = false;
  String? _error;

  @override
  void dispose() {
    _nota.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (_enviando || widget.orden.items.isEmpty) return;
    setState(() {
      _enviando = true;
      _error = null;
    });
    try {
      await widget.onEnviar(widget.orden.paraEnviar(nota: _nota.text));
      widget.orden.vaciar();
      if (mounted) setState(() => _enviada = true);
    } catch (e) {
      if (mounted) setState(() => _error = mensaje(e, 'No se pudo enviar. Intenta de nuevo.'));
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) => HojaMenu(
        theme: widget.theme,
        icono: Icons.assignment_outlined,
        titulo: widget.titulo,
        subtitulo: widget.mesaNombre,
        child: _enviada
            ? _Enviada(theme: widget.theme, exito: _exito)
            : ListenableBuilder(listenable: widget.orden, builder: (_, _) => _porEnviar()),
      );

  Widget _porEnviar() {
    final t = widget.theme;
    final o = widget.orden;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            children: [
              if (o.items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text('Busca o navega el menú y agrega productos.',
                      textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: t.textMuted)),
                ),
              for (final item in o.items)
                CartItemTile(
                  item: item,
                  theme: t,
                  onRemove: () => o.quitar(buildOrderItemKey(item)),
                  onUpdate: (d) => o.cambiarCantidad(buildOrderItemKey(item), d),
                ),
              const SizedBox(height: 4),
              _CampoNota(controller: _nota, campo: _campo, theme: t, onChanged: o.esOtroPedido),
            ],
          ),
        ),
        Divider(height: 1, color: t.border),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                Expanded(child: Text('Total', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: t.textMuted))),
                Text(precio(o.total), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: t.text)),
              ]),
              if (_error != null) ...[
                const SizedBox(height: 6),
                Text(_error!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFFEF4444))),
              ],
              const SizedBox(height: 10),
              BotonMenu(
                theme: t,
                texto: widget.textoEnviar,
                icono: Icons.check_circle_outline,
                enviando: _enviando,
                onPressed: o.items.isEmpty ? null : _enviar,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CampoNota extends StatelessWidget {
  const _CampoNota({required this.controller, required this.campo, required this.theme, required this.onChanged});

  final TextEditingController controller;
  final NotaOrden campo;
  final MenuTheme theme;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final t = theme;
    final borde = OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: t.border));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${campo.etiqueta} (opcional)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: t.textMuted)),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          maxLength: 250,
          onChanged: (_) => onChanged(),
          textCapitalization: TextCapitalization.sentences,
          style: TextStyle(fontSize: 14, color: t.text),
          decoration: InputDecoration(
            hintText: campo.ejemplo,
            hintStyle: TextStyle(fontSize: 14, color: t.textMuted),
            counterText: '',
            filled: true,
            fillColor: t.surfaceAlt,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            border: borde,
            enabledBorder: borde,
          ),
        ),
        if (campo.ayuda != null) ...[
          const SizedBox(height: 4),
          Text(campo.ayuda!, style: TextStyle(fontSize: 12, color: t.textMuted)),
        ],
      ],
    );
  }
}

class _Enviada extends StatelessWidget {
  const _Enviada({required this.theme, required this.exito});

  final MenuTheme theme;
  final ExitoOrden exito;

  @override
  Widget build(BuildContext context) {
    final t = theme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.check_circle_outline, size: 52, color: t.primary),
          const SizedBox(height: 12),
          Text(exito.titulo, textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: t.text)),
          const SizedBox(height: 4),
          Text(exito.texto, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: t.textMuted)),
          const SizedBox(height: 20),
          BotonMenu(theme: t, texto: 'Agregar más productos', onPressed: () => Navigator.pop(context)),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
            child: Text(exito.otra, style: TextStyle(color: t.textMuted, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
