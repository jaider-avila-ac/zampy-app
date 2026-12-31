import 'package:flutter/material.dart';

import '../../../../../services/live_editor_service.dart';
import '../../../../../shared/app_colors.dart';
import '../../../../../shared/borrador.dart';
import '../../../../orders/components/comun/envio.dart';
import '../editor_models.dart';

const _maxOpcionesGrupo = 30; // tope por grupo (coincide con el backend)

/// Crear ([grupo] null) o editar un grupo de opciones. Se cierra solo cuando quedó guardado.
class GrupoSheet extends StatefulWidget {
  const GrupoSheet({super.key, required this.menuCodigo, this.grupo, required this.orden});

  final String menuCodigo;
  final LiveGroup? grupo;

  /// El lugar que ocupa en la lista.
  final int orden;

  @override
  State<GrupoSheet> createState() => _GrupoSheetState();
}

class _GrupoSheetState extends State<GrupoSheet> with Envio, ConBorrador {
  LiveGroup? get _grupo => widget.grupo;
  late final _nombre = TextEditingController(text: _grupo?.name ?? '');
  late final _maximo = TextEditingController(text: '${_grupo?.seleccionMax ?? 2}');
  late bool _activo = _grupo?.isActive ?? true;
  late bool _informativo = _grupo?.informativo ?? false;
  late String _modo = _grupo?.seleccionModo ?? 'ninguno';
  late List<_Opcion> _opciones = [
    for (final i in _grupo?.items ?? const <Map<String, dynamic>>[])
      _Opcion(i['name'] as String? ?? '', ((i['price'] as num?)?.toDouble() ?? 0).toStringAsFixed(0)),
  ];

  @override
  String get claveBorrador => 'grupo-${widget.menuCodigo}-${_grupo?.codigo ?? 'nuevo'}';
  @override
  Map<String, TextEditingController> get textosBorrador => {'nombre': _nombre, 'maximo': _maximo};
  @override
  Map<String, dynamic> otrosBorrador() => {
    'activo': _activo,
    'informativo': _informativo,
    'modo': _modo,
    'opciones': [
      for (final o in _opciones) {'nombre': o.nombre.text, 'precio': o.precio.text},
    ],
  };
  @override
  void aplicarBorrador(Map<String, dynamic> datos) {
    _activo = datos['activo'] as bool? ?? _activo;
    _informativo = datos['informativo'] as bool? ?? _informativo;
    _modo = datos['modo'] as String? ?? _modo;
    if (datos['opciones'] case final List opciones) {
      for (final o in _opciones) {
        o.dispose();
      }
      _opciones = [for (final o in opciones) _Opcion(o['nombre'] as String, o['precio'] as String)];
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _maximo.dispose();
    for (final o in _opciones) {
      o.dispose();
    }
    super.dispose();
  }

  Map<String, dynamic> get _datos => {
    'name': _nombre.text.trim(),
    'isActive': _activo,
    'order': widget.orden,
    'informativo': _informativo,
    'seleccionModo': _informativo ? 'ninguno' : _modo,
    'seleccionMax': !_informativo && _modo == 'fijo' ? (int.tryParse(_maximo.text) ?? 1).clamp(1, 30) : null,
    'items': [
      for (final o in _opciones)
        if (o.nombre.text.trim().isNotEmpty)
          {'name': o.nombre.text.trim(), 'isActive': true, 'price': double.tryParse(o.precio.text) ?? 0},
    ],
  };

  void _guardar() {
    if (_nombre.text.trim().isEmpty) return;
    enviar(() async {
      final grupo = _grupo;
      grupo == null
          ? await LiveEditorService.createGroup(widget.menuCodigo, _datos)
          : await LiveEditorService.updateGroup(widget.menuCodigo, grupo.codigo, _datos);
      return true;
    });
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.viewInsetsOf(context).bottom + 16),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _grupo == null ? 'Nuevo grupo' : 'Editar grupo',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _nombre,
            decoration: const InputDecoration(labelText: 'Nombre *'),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Activo', style: TextStyle(fontSize: 13)),
            value: _activo,
            onChanged: (v) => setState(() => _activo = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Solo informativo', style: TextStyle(fontSize: 13)),
            subtitle: const Text(
              'Sus elementos solo se muestran. El cliente no los selecciona ni cambian el precio.',
              style: TextStyle(fontSize: 11, color: AppColors.kTextMuted),
            ),
            value: _informativo,
            onChanged: (v) => setState(() => _informativo = v),
          ),
          if (!_informativo) ..._limite(),
          const SizedBox(height: 10),
          const Text('Opciones', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          for (final o in _opciones)
            _FilaOpcion(
              key: ObjectKey(o),
              opcion: o,
              onCambio: () => setState(() {}),
              onQuitar: () => setState(() {
                _opciones.remove(o);
                o.dispose();
              }),
            ),
          TextButton.icon(
            onPressed: _opciones.length >= _maxOpcionesGrupo ? null : () => setState(() => _opciones.add(_Opcion('', '0'))),
            icon: const Icon(Icons.add, size: 14),
            label: const Text('Agregar opción'),
          ),
          // El aviso solo aparece al acercarse al tope
          if (_maxOpcionesGrupo - _opciones.length <= 2)
            Text(
              _opciones.length >= _maxOpcionesGrupo
                  ? 'Llegaste al máximo ($_maxOpcionesGrupo opciones).'
                  : 'Puedes agregar ${_maxOpcionesGrupo - _opciones.length} más.',
              style: const TextStyle(fontSize: 11, color: AppColors.kTextMuted),
            ),
          avisoDeEnvio(),
          Row(
            children: [
              const Spacer(),
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
              FilledButton(onPressed: enviando ? null : _guardar, child: Text(enviando ? 'Guardando…' : 'Guardar')),
            ],
          ),
        ],
      ),
    ),
  );

  List<Widget> _limite() => [
    const SizedBox(height: 4),
    const Text('Límite de selección', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
    const Text(
      'Cuántas opciones puede elegir el cliente.',
      style: TextStyle(fontSize: 11, color: AppColors.kTextMuted),
    ),
    for (final (modo, titulo, detalle) in const [
      ('ninguno', 'Sin límite', 'Elige las que quiera.'),
      ('fijo', 'Número fijo', 'Elige hasta N opciones.'),
      (
        'segun_cantidad',
        'Lo pongo en cada producto',
        'Al marcar este grupo en un producto, ahí mismo escribes cuántas puede elegir y el precio (ej. "2 bolas", "4 ingredientes").',
      ),
    ])
      _OpcionLimite(
        activo: _modo == modo,
        titulo: titulo,
        detalle: detalle,
        onTap: () => setState(() => _modo = modo),
      ),
    if (_modo == 'fijo')
      Padding(
        padding: const EdgeInsets.only(left: 24, top: 4, bottom: 4),
        child: Row(
          children: [
            const Text('Elige hasta ', style: TextStyle(fontSize: 13)),
            SizedBox(
              width: 56,
              child: TextField(
                controller: _maximo,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(isDense: true),
              ),
            ),
            const Text(' opciones', style: TextStyle(fontSize: 13)),
          ],
        ),
      ),
  ];
}

class _Opcion {
  _Opcion(String nombre, String precio)
    : nombre = TextEditingController(text: nombre),
      precio = TextEditingController(text: precio);
  final TextEditingController nombre;
  final TextEditingController precio;

  void dispose() {
    nombre.dispose();
    precio.dispose();
  }
}

class _FilaOpcion extends StatelessWidget {
  const _FilaOpcion({super.key, required this.opcion, required this.onCambio, required this.onQuitar});

  final _Opcion opcion;
  final VoidCallback onCambio;
  final VoidCallback onQuitar;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      children: [
        Expanded(
          child: TextField(
            controller: opcion.nombre,
            decoration: const InputDecoration(hintText: 'Opción', isDense: true),
            onChanged: (_) => onCambio(),
          ),
        ),
        const SizedBox(width: 6),
        SizedBox(
          width: 70,
          child: TextField(
            controller: opcion.precio,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: 'Precio', isDense: true),
            onChanged: (_) => onCambio(),
          ),
        ),
        IconButton(tooltip: 'Quitar opción', onPressed: onQuitar, icon: const Icon(Icons.close, size: 16)),
      ],
    ),
  );
}

class _OpcionLimite extends StatelessWidget {
  const _OpcionLimite({
    required this.activo,
    required this.titulo,
    required this.detalle,
    required this.onTap,
  });
  final bool activo;
  final String titulo;
  final String detalle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: activo ? color : const Color(0xFFE2E8F0), width: activo ? 1.5 : 1),
          borderRadius: BorderRadius.circular(10),
          color: activo ? color.withValues(alpha: 0.06) : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(activo ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                size: 18, color: activo ? color : const Color(0xFF94A3B8)),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: activo ? color : null)),
                  Text(detalle, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
