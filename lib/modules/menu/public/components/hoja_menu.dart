import 'package:flutter/material.dart' hide MenuTheme;

import '../../../../shared/responsive.dart';
import '../models/public_menu_model.dart';

/// Abre una hoja con los colores del menú. En tablet no ocupa todo el ancho y sube con el teclado.
Future<T?> abrirHojaMenu<T>(BuildContext context, Widget hoja) => showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: hojaConstraints(context),
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom), child: hoja),
    );

/// El marco de esas hojas: título, cerrar y contenido.
class HojaMenu extends StatelessWidget {
  const HojaMenu({super.key, required this.theme, required this.titulo, this.subtitulo, this.icono, required this.child});

  final MenuTheme theme;
  final String titulo;
  final String? subtitulo;
  final IconData? icono;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = theme;
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.88),
      decoration: BoxDecoration(color: t.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 8, 8),
            child: Row(children: [
              if (icono != null) ...[Icon(icono, size: 18, color: t.primary), const SizedBox(width: 8)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: t.text)),
                    if (subtitulo != null)
                      Text(subtitulo!,
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: t.textMuted)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Cerrar',
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.close, color: t.textMuted, size: 20),
              ),
            ]),
          ),
          Divider(height: 1, color: t.border),
          Flexible(child: child),
        ],
      ),
    );
  }
}

/// El botón principal con el color del menú.
class BotonMenu extends StatelessWidget {
  const BotonMenu({super.key, required this.theme, required this.texto, required this.onPressed, this.enviando = false, this.icono});

  final MenuTheme theme;
  final String texto;
  final IconData? icono;
  final bool enviando;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 48,
        width: double.infinity,
        child: FilledButton(
          onPressed: enviando ? null : onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: theme.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(theme.buttonRadius.clamp(0, 24))),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            if (enviando) ...[
              const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
              const SizedBox(width: 8),
            ] else if (icono != null) ...[
              Icon(icono, size: 18),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(enviando ? 'Un momento…' : texto,
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ]),
        ),
      );
}
