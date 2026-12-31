import 'package:flutter/material.dart' hide MenuTheme;

import '../../../../services/interaccion_service.dart';
import '../../../../shared/borrador.dart';
import '../../../../shared/accion.dart';
import '../models/public_menu_model.dart';
import 'hoja_menu.dart';

/// Reportar al administrador de Zammpy una reseña o, sin ella, el menú (equivale a ReporteModal.jsx).
/// Se cierra con true si se envió.
class HojaReporte extends StatefulWidget {
  const HojaReporte({super.key, required this.theme, required this.menuSlug, this.resena});

  final MenuTheme theme;
  final String menuSlug;
  final String? resena;

  @override
  State<HojaReporte> createState() => _HojaReporteState();
}

class _HojaReporteState extends State<HojaReporte> with Accion, ConBorrador {
  final _detalle = TextEditingController();
  List<MotivoReporte> _motivos = const [];
  String? _motivo;

  @override
  String get claveBorrador => 'reporte-${widget.menuSlug}-${widget.resena ?? 'menu'}';
  @override
  Map<String, TextEditingController> get textosBorrador => {'detalle': _detalle};
  @override
  Map<String, dynamic> otrosBorrador() => {'motivo': _motivo};
  @override
  void aplicarBorrador(Map<String, dynamic> datos) => _motivo = datos['motivo'] as String? ?? _motivo;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  @override
  void dispose() {
    _detalle.dispose();
    super.dispose();
  }

  Future<void> _cargar() => intentar(() async => _motivos = await InteraccionService.motivosReporte(),
      siFalla: 'No se pudieron cargar los motivos.');

  Future<void> _enviar() async {
    final ok = await intentar(() => InteraccionService.reportar(widget.menuSlug,
        motivo: _motivo!, detalle: _detalle.text.trim(), resena: widget.resena));
    if (!ok || !mounted) return;
    borradorGuardado();
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    return HojaMenu(
      theme: t,
      titulo: widget.resena == null ? 'Reportar menú' : 'Reportar reseña',
      child: Material(
        color: Colors.transparent,
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          children: [
            Text('Lo revisa el equipo de Zammpy. Nadie más sabrá que lo reportaste.',
                style: TextStyle(fontSize: 14, color: t.textMuted)),
            const SizedBox(height: 6),
            RadioGroup<String>(
              groupValue: _motivo,
              onChanged: (v) => setState(() => _motivo = v),
              child: Column(children: [
                for (final m in _motivos)
                  RadioListTile<String>(
                    value: m.codigo,
                    title: Text(m.texto, style: TextStyle(fontSize: 14, color: t.text)),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    fillColor: WidgetStateProperty.resolveWith(
                        (e) => e.contains(WidgetState.selected) ? t.primary : t.textMuted),
                  ),
              ]),
            ),
            if (_motivos.isNotEmpty)
              TextField(
                controller: _detalle,
                maxLines: 2,
                maxLength: 300,
                style: TextStyle(fontSize: 14, color: t.text),
                decoration: InputDecoration(
                  hintText: 'Cuéntanos más (opcional)',
                  hintStyle: TextStyle(fontSize: 14, color: t.textMuted),
                  counterStyle: TextStyle(color: t.textMuted),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: t.border), borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: t.primary), borderRadius: BorderRadius.circular(12)),
                ),
              ),
            avisoDeAccion(),
            const SizedBox(height: 8),
            if (_motivos.isEmpty)
              BotonMenu(theme: t, texto: 'Volver a intentar', enviando: enviando, onPressed: _cargar)
            else
              BotonMenu(theme: t, texto: 'Enviar reporte', enviando: enviando, onPressed: _motivo == null ? null : _enviar),
          ],
        ),
      ),
    );
  }
}
