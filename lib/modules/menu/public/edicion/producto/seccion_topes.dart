import 'package:flutter/material.dart';

import '../../../../../shared/app_colors.dart';
import '../../../editor/live/editor_models.dart';
import '../comun/guardar.dart';
import 'fila_tope.dart';
import 'topes_grupo.dart';

// Equivalente a src/modules/menu/public/edicion/producto/SeccionTopes.jsx en React.

/// Cuántos elementos puede elegir el cliente de los grupos marcados y a qué precio.
class SeccionTopes extends StatelessWidget {
  const SeccionTopes({
    super.key,
    required this.topes,
    required this.grupos,
    required this.mostrarErrores,
    required this.onCambio,
  });

  final TopesProducto topes;
  final List<LiveGroup> grupos;
  final bool mostrarErrores;
  final VoidCallback onCambio;

  @override
  Widget build(BuildContext context) {
    final lleno = topes.filas.length >= maxTopes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 24),
        Text(
          grupos.isEmpty ? 'Opciones con precio' : '¿Cuántos puede elegir de ${nombresGrupos(grupos)}?',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.kTextPrimary),
        ),
        const SizedBox(height: 2),
        Text(
          grupos.isEmpty
              ? 'Ningún grupo marcado usa estas opciones: solo cambian el precio. Si no las necesitas, quítalas.'
              : 'Agrega una opción por cada precio. Ese precio reemplaza el del producto. '
                  'Si no escribes ninguna, el cliente elige sin límite.',
          style: const TextStyle(fontSize: 13, color: AppColors.kTextSecondary),
        ),
        const SizedBox(height: 12),
        for (final f in topes.filas)
          FilaTope(
            key: ObjectKey(f),
            fila: f,
            grupos: grupos,
            error: mostrarErrores && topes.faltaNombre(f) ? 'Escribe el nombre de esta opción.' : null,
            onCambio: onCambio,
            onQuitar: () {
              topes.quitar(f);
              onCambio();
            },
          ),
        OutlinedButton.icon(
          onPressed: lleno
              ? null
              : () {
                  topes.agregar();
                  onCambio();
                },
          icon: const Icon(Icons.add, size: 16),
          label: const Text('Agregar otra opción'),
        ),
        if (lleno)
          const Text(
            'Llegaste al máximo ($maxTopes).',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: AppColors.kTextMuted),
          ),
        const SizedBox(height: 12),
        CampoTexto(
          etiqueta: 'Título que ve el cliente (opcional)',
          hint: 'Ej: ¿Cuántas bolas?',
          controller: topes.titulo,
          maxLength: 40,
        ),
      ],
    );
  }
}
