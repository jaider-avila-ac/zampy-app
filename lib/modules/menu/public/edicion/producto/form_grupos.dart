import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../services/live_editor_service.dart';
import '../../../../../shared/app_colors.dart';
import '../../../editor/live/editor_models.dart';
import '../../models/public_menu_model.dart';
import '../comun/guardar.dart';
import 'seccion_topes.dart';
import 'topes_grupo.dart';

// Equivalente a src/modules/menu/public/edicion/producto/FormGrupos.jsx en React.

/// Los grupos de opciones del menú que aplican al producto (se crean una vez y se usan en varios productos).
class FormGrupos extends StatefulWidget {
  const FormGrupos({
    super.key,
    required this.menuCodigo,
    required this.producto,
    required this.onListo,
    this.cargarGrupos = _gruposDelMenu,
    this.guardarParte = LiveEditorService.updateProductPart,
  });

  final String menuCodigo;
  final MenuProduct producto;
  final Future<void> Function() onListo;
  final Future<List<LiveGroup>> Function(String menuCodigo) cargarGrupos;
  final Future<void> Function(String menuCodigo, String producto, String parte, Object cuerpo) guardarParte;

  static Future<List<LiveGroup>> _gruposDelMenu(String menuCodigo) async =>
      (await LiveEditorService.load(menuCodigo)).groups;

  @override
  State<FormGrupos> createState() => _FormGruposState();
}

const _maxGrupos = 6; // tope por producto (coincide con el backend)

class _FormGruposState extends State<FormGrupos> with GuardarSeccion {
  List<LiveGroup>? _grupos;
  late final Set<String> _elegidos = {...widget.producto.grupoIds};
  late final _topes = TopesProducto(widget.producto);
  bool _mostrarErrores = false;

  List<LiveGroup> get _conTopes =>
      [for (final g in _grupos ?? const <LiveGroup>[]) if (_elegidos.contains(g.codigo) && usaTopes(g)) g];

  // Las opciones ya guardadas se siguen viendo aunque se desmarque el grupo: el cliente las ve igual.
  bool get _verTopes => _conTopes.isNotEmpty || _topes.conDatos;

  @override
  void initState() {
    super.initState();
    widget
        .cargarGrupos(widget.menuCodigo)
        .catchError((_) => <LiveGroup>[])
        .then((g) {
      if (mounted) setState(() => _grupos = g);
    });
  }

  @override
  void dispose() {
    _topes.dispose();
    super.dispose();
  }

  void _guardarTodo() {
    if (_verTopes && _topes.filas.any(_topes.faltaNombre)) {
      setState(() => _mostrarErrores = true);
      return;
    }
    guardar(
      () async {
        await widget.guardarParte(widget.menuCodigo, widget.producto.id, 'grupos', [..._elegidos]);
        if (_topes.cambio) {
          await widget.guardarParte(widget.menuCodigo, widget.producto.id, 'cantidades', _topes.cuerpo);
        }
      },
      onListo: widget.onListo,
    );
  }

  @override
  Widget build(BuildContext context) {
    final grupos = _grupos;
    if (grupos == null) return cargandoPanel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Los grupos son opciones que el cliente elige (salsas, acompañantes, bebidas…). '
          'Se crean una vez y se usan en varios productos.',
          style: TextStyle(fontSize: 13, color: AppColors.kTextSecondary),
        ),
        const SizedBox(height: 10),
        if (grupos.isEmpty) const Text('Aún no tienes grupos.', style: TextStyle(fontSize: 13)),
        for (final g in grupos)
          Builder(builder: (_) {
            final elegido = _elegidos.contains(g.codigo);
            final bloqueado = !elegido && _elegidos.length >= _maxGrupos;
            return CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: elegido,
              onChanged: bloqueado
                  ? null
                  : (v) => setState(() => v == true ? _elegidos.add(g.codigo) : _elegidos.remove(g.codigo)),
              title: Text(g.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              secondary: Text('${g.items.length} opciones', style: const TextStyle(fontSize: 11, color: AppColors.kTextMuted)),
            );
          }),
        // El aviso solo aparece al acercarse al tope
        if (_maxGrupos - _elegidos.length <= 2)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              _elegidos.length >= _maxGrupos
                  ? 'Llegaste al máximo ($_maxGrupos grupos).'
                  : 'Puedes elegir ${_maxGrupos - _elegidos.length} grupo(s) más.',
              style: const TextStyle(fontSize: 11, color: AppColors.kTextMuted),
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.push('/menus/${widget.menuCodigo}/edit?tab=groups');
            },
            child: const Text('Crear o editar grupos'),
          ),
        ),
        if (_verTopes)
          SeccionTopes(
            topes: _topes,
            grupos: _conTopes,
            mostrarErrores: _mostrarErrores,
            onCambio: () => setState(() {}),
          ),
        const SizedBox(height: 8),
        BotonGuardar(guardando: guardando, onPressed: _guardarTodo),
      ],
    );
  }
}
