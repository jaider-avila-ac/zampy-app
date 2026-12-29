import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../context/notificacion_context.dart';
import '../../../../shared/app_colors.dart';
import '../../../../shared/avisos.dart';
import '../../../../shared/confirmar_dialog.dart';
import '../../../orders/components/comun/estados_lista.dart';
import '../../../orders/hooks/eventos_pedidos.dart';
import '../../../orders/hooks/pagina_cursor.dart' show mensaje;
import '../../hooks/use_personas_mesa.dart';

/// Quiénes están pidiendo desde su celular en la mesa, con la opción de sacar a alguien.
class PersonasMesa extends StatefulWidget {
  const PersonasMesa({super.key, required this.menu, required this.mesa});

  final String menu;
  final String mesa;

  @override
  State<PersonasMesa> createState() => _PersonasMesaState();
}

class _PersonasMesaState extends State<PersonasMesa> {
  late final _personas = UsePersonasMesa(widget.menu, widget.mesa);
  late final EventosPedidos _eventos;

  @override
  void initState() {
    super.initState();
    _eventos = EventosPedidos(context.read<NotificacionContext>(), widget.menu, _personas.cargar);
    _personas.cargar();
  }

  @override
  void dispose() {
    _eventos.cerrar();
    _personas.dispose();
    super.dispose();
  }

  Future<void> _sacar(PersonaMesa p) async {
    final c = Confirmacion('¿Sacar a ${p.nombre} de la mesa?',
        'No podrá volver a pedir desde ese celular. Lo que ya pidió sigue en la cuenta.', 'Sacar',
        peligro: true);
    if (!await confirmar(context, c)) return;
    try {
      await _personas.retirar(p);
    } catch (e) {
      if (mounted) avisar(context, mensaje(e, 'No se pudo sacar a esta persona.'), error: true);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _personas,
        builder: (context, _) {
          final personas = _personas.personas;
          if (_personas.error != null) return ErrorLista(_personas.error!);
          if (personas == null) {
            return const Padding(
              padding: EdgeInsets.all(12),
              child: Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))),
            );
          }
          if (personas.isEmpty) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('Todavía no ha entrado nadie.', style: TextStyle(fontSize: 14, color: Color(0xFF64748B))),
            );
          }
          return Column(children: [
            for (final p in personas)
              Row(children: [
                Expanded(
                  child: Text(p.nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.kTextPrimary)),
                ),
                IconButton(
                  tooltip: 'Sacar a ${p.nombre}',
                  onPressed: () => _sacar(p),
                  icon: const Icon(Icons.person_remove_outlined, size: 20, color: Color(0xFF64748B)),
                ),
              ]),
          ]);
        },
      );
}
