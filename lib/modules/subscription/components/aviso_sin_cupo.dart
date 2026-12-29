import 'package:flutter/material.dart';

import '../../../services/live_editor_service.dart';
import '../../../shared/avisos.dart';
import '../utils/cupo_plan.dart';
import 'aviso_cupo.dart';

// Equivalente a src/modules/subscription/components/AvisoSinCupo.jsx en React.

/// El aviso de cupo lleno con su salida: activar la prueba gratis si el menú aún no se publica y puede usarla, o ir al
/// plan. onActivada recibe el cupo nuevo · onVerPlan: null si quien edita no es quien paga.
class AvisoSinCupo extends StatefulWidget {
  const AvisoSinCupo({
    super.key,
    required this.aviso,
    required this.menuCodigo,
    required this.limites,
    required this.onActivada,
    this.onVerPlan,
  });

  final AvisoDeCupo aviso;
  final String menuCodigo;
  final LimitesPlan limites;
  final Future<void> Function(LimitesPlan nuevos) onActivada;
  final VoidCallback? onVerPlan;

  @override
  State<AvisoSinCupo> createState() => _AvisoSinCupoState();
}

class _AvisoSinCupoState extends State<AvisoSinCupo> {
  bool _activando = false;

  Future<void> _activar(PruebaPrevia prueba) async {
    setState(() => _activando = true);
    try {
      final nuevos = await LiveEditorService.activarPrueba(widget.menuCodigo);
      // el aviso va antes: con el cupo nuevo esta tarjeta desaparece
      if (mounted) avisar(context, 'Prueba gratis activada. Tus ${prueba.dias} días empiezan cuando publiques.');
      await widget.onActivada(nuevos);
    } catch (e) {
      if (mounted) avisar(context, e.toString().replaceFirst('Exception: ', ''), error: true);
    } finally {
      if (mounted) setState(() => _activando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prueba = widget.limites.prueba;
    if (prueba == null || !prueba.disponible) {
      return AvisoCupo(aviso: widget.aviso, texto: 'Ver mi plan', onAccion: widget.onVerPlan);
    }
    return AvisoCupo(
      aviso: AvisoDeCupo(
        widget.aviso.titulo,
        '${widget.aviso.detalle} Con la prueba gratis llegas a ${prueba.limiteProductos} productos y '
        '${prueba.limiteCategorias} categorías; tus ${prueba.dias} días empiezan cuando publiques.',
      ),
      texto: 'Activar prueba gratis',
      cargando: _activando,
      onAccion: () => _activar(prueba),
    );
  }
}
