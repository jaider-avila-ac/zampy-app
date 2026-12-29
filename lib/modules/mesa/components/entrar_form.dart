import 'package:flutter/material.dart';

import 'accion_pantalla.dart';

/// Entrar a la mesa: sin cuenta se escribe el nombre; con la sesión abierta va el registrado.
class EntrarForm extends StatefulWidget {
  const EntrarForm({super.key, required this.registrado, required this.onEntrar});

  final bool registrado;
  final Future<void> Function(String? nombre) onEntrar;

  @override
  State<EntrarForm> createState() => _EntrarFormState();
}

class _EntrarFormState extends State<EntrarForm> {
  final _nombre = TextEditingController();

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.registrado) return AccionPantalla(texto: 'Ver el menú', accion: () => widget.onEntrar(null));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _nombre,
          maxLength: 40,
          textAlign: TextAlign.center,
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.givenName],
          style: const TextStyle(fontSize: 18),
          decoration: InputDecoration(
            hintText: 'Tu nombre',
            counterText: '',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder(
          valueListenable: _nombre,
          builder: (_, v, _) => AccionPantalla(
            texto: 'Ver el menú',
            activo: v.text.trim().isNotEmpty,
            accion: () => widget.onEntrar(v.text.trim()),
          ),
        ),
      ],
    );
  }
}
