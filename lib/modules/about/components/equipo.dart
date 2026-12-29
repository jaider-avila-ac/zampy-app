import 'package:flutter/material.dart';

const _equipo = [
  (nombre: 'Jaider Avila', foto: 'assets/creadores/jaider-avila.webp'),
  (nombre: 'Juan Pérez Díaz', foto: 'assets/creadores/juan-perez.webp'),
  (nombre: 'Santiago Altamiranda', foto: 'assets/creadores/santiago-altamiranda.webp'),
];

/// Los principales encargados de Zammpy.
/// Equivalente a src/modules/about/components/Equipo.jsx en React
class Equipo extends StatelessWidget {
  const Equipo({super.key});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Quiénes lideran Zammpy',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 4),
          const Text(
            'Ingenieros de sistemas y principales encargados del proyecto.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Color(0xFF475569), height: 1.5),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              for (final persona in _equipo)
                Expanded(child: _Persona(nombre: persona.nombre, foto: persona.foto)),
            ],
          ),
        ],
      );
}

class _Persona extends StatelessWidget {
  const _Persona({required this.nombre, required this.foto});
  final String nombre;
  final String foto;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 48),
            child: ClipOval(child: Image.asset(foto, excludeFromSemantics: true)),
          ),
          const SizedBox(height: 8),
          Text(
            nombre,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF0F172A), height: 1.35),
          ),
        ],
      );
}
