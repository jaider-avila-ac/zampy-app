import 'package:flutter/material.dart';

import '../../../../../shared/app_colors.dart';
import '../../../../../shared/borrador.dart';
import '../../../../subscription/utils/cupo_plan.dart';
import '../../../editor/live/editor_models.dart';
import '../comun/guardar.dart';
import '../producto/cupo_menu.dart';

// Equivalente a src/modules/menu/public/edicion/categorias/NuevaCategoria.jsx en React.

/// Crear una categoría: nombre y si sus productos llevan foto.
class NuevaCategoria extends StatefulWidget {
  const NuevaCategoria({super.key, required this.menuCodigo, required this.categorias, required this.cupo, required this.onCrear, required this.creando, required this.bloqueado});

  final String menuCodigo;

  /// Las que ya hay, para saber si cabe otra.
  final List<LiveCategory> categorias;
  final CupoMenu cupo;

  /// Devuelve true si se creó.
  final Future<bool> Function(String nombre, String tipo) onCrear;
  final bool creando;
  final bool bloqueado;

  @override
  State<NuevaCategoria> createState() => _NuevaCategoriaState();
}

class _NuevaCategoriaState extends State<NuevaCategoria> with ConBorrador {
  final _nombre = TextEditingController();
  String _tipo = 'con_imagenes';

  @override
  String get claveBorrador => 'categoria-${widget.menuCodigo}-nueva';
  @override
  Map<String, TextEditingController> get textosBorrador => {'nombre': _nombre};
  @override
  Map<String, dynamic> otrosBorrador() => {'tipo': _tipo};
  @override
  void aplicarBorrador(Map<String, dynamic> datos) => _tipo = datos['tipo'] as String? ?? _tipo;

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  Future<void> _crear() async {
    if (!await widget.onCrear(_nombre.text, _tipo)) return;
    _nombre.clear();
    borradorGuardado();
  }

  AvisoDeCupo? get _aviso => avisoCupoCategorias(
        widget.cupo.limites,
        conFotos: widget.categorias.where((c) => c.tipoContenido != 'sin_imagenes').length,
        total: widget.categorias.length,
        vaConFoto: _tipo == 'con_imagenes',
      );

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.kCardBorder),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Nueva categoría', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            CampoTexto(etiqueta: 'Nombre', hint: 'Ej: Hamburguesas', controller: _nombre, maxLength: 50,
                onChanged: (_) => setState(() {})),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'con_imagenes', icon: Icon(Icons.image_outlined, size: 16), label: Text('Con fotos')),
                ButtonSegment(value: 'sin_imagenes', icon: Icon(Icons.text_fields, size: 16), label: Text('Solo texto')),
              ],
              selected: {_tipo},
              onSelectionChanged: (s) => setState(() => _tipo = s.first),
            ),
            const SizedBox(height: 12),
            if (_aviso case final aviso?) widget.cupo.tarjeta(aviso),
            BotonGuardar(
              texto: 'Crear categoría',
              guardando: widget.creando,
              onPressed: _nombre.text.trim().isEmpty || _aviso != null || widget.bloqueado ? null : _crear,
            ),
          ],
        ),
      );
}
