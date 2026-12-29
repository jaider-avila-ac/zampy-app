import 'dart:async';

import 'package:flutter/material.dart';

import 'app_colors.dart';

/// El aviso en pantalla: uno a la vez, el nuevo reemplaza al anterior.
OverlayEntry? _actual;

/// Aviso corto al pie de la pantalla (equivale a useToast de React). Va en la capa más alta de la app, así se ve también
/// con un panel o un diálogo abierto: un SnackBar quedaría tapado detrás.
void avisar(BuildContext context, String texto, {bool error = false}) {
  final capa = Overlay.maybeOf(context, rootOverlay: true);
  if (capa == null) return;
  _quitar(_actual);
  late final OverlayEntry entrada;
  entrada = OverlayEntry(
    builder: (_) => _Aviso(texto: texto, error: error, alCerrar: () => _quitar(entrada)),
  );
  _actual = entrada;
  capa.insert(entrada);
}

void _quitar(OverlayEntry? entrada) {
  if (entrada == null || entrada != _actual) return;
  _actual = null;
  entrada.remove();
}

class _Aviso extends StatefulWidget {
  const _Aviso({required this.texto, required this.error, required this.alCerrar});

  final String texto;
  final bool error;
  final VoidCallback alCerrar;

  @override
  State<_Aviso> createState() => _AvisoState();
}

class _AvisoState extends State<_Aviso> {
  late final Timer _cierre = Timer(const Duration(seconds: 4), widget.alCerrar);

  @override
  void initState() {
    super.initState();
    _cierre;
  }

  @override
  void dispose() {
    _cierre.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Positioned(
        left: 0,
        right: 0,
        bottom: MediaQuery.viewInsetsOf(context).bottom,
        child: SafeArea(
          minimum: const EdgeInsets.all(16),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Semantics(
                liveRegion: true,
                child: Material(
                  color: widget.error ? AppColors.kRed : AppColors.kBlue,
                  elevation: 6,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: widget.alCerrar,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: SizedBox(
                        width: double.infinity,
                        child: Text(widget.texto, style: const TextStyle(fontSize: 14, color: Colors.white)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
