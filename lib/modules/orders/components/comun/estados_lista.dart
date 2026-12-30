import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';

// Piezas de estado compartidas por las pestañas de pedidos y cuentas.

class CargandoLista extends StatelessWidget {
  const CargandoLista({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 72),
        child: Center(child: CircularProgressIndicator(color: AppColors.kBlue, strokeWidth: 2.5)),
      );
}

class ListaVacia extends StatelessWidget {
  const ListaVacia({super.key, required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 16),
        child: Column(
          children: [
            Icon(icono, size: 40, color: AppColors.kTextMuted.withValues(alpha: 0.45)),
            const SizedBox(height: 10),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.kTextMuted),
            ),
          ],
        ),
      );
}

/// Lo que no se pudo cargar, dentro de una lista que sí se ve.
class ErrorLista extends StatelessWidget {
  const ErrorLista(this.mensaje, {super.key});

  final String mensaje;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.kCardBorder),
        ),
        child: Row(children: [
          const Icon(Icons.info_outline, size: 18, color: AppColors.kBlue),
          const SizedBox(width: 10),
          Expanded(
            child: Text(mensaje, style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.kTextPrimary)),
          ),
        ]),
      );
}

/// Toda la pantalla cuando no se pudo cargar, con la forma de volver a intentarlo.
class ErrorPantalla extends StatelessWidget {
  const ErrorPantalla(this.mensaje, {super.key, this.onReintentar});

  final String mensaje;
  final VoidCallback? onReintentar;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.cloud_off_outlined, size: 52, color: AppColors.kBlue),
              const SizedBox(height: 16),
              const Text('No pudimos mostrar esto',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.kTextPrimary)),
              const SizedBox(height: 6),
              Text(mensaje,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, height: 1.45, color: AppColors.kTextSecondary)),
              if (onReintentar != null) ...[
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: onReintentar,
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 46)),
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Reintentar'),
                ),
              ],
            ]),
          ),
        ),
      );
}

class CargarMasBoton extends StatelessWidget {
  const CargarMasBoton({super.key, required this.hayMas, required this.cargando, required this.onPressed});

  final bool hayMas;
  final bool cargando;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (!hayMas) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Center(
        child: OutlinedButton(
          onPressed: cargando ? null : onPressed,
          child: cargando
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Cargar más'),
        ),
      ),
    );
  }
}

/// Tarjeta blanca con borde, el contenedor de las listas.
class TarjetaLista extends StatelessWidget {
  const TarjetaLista({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.kCardBorder),
        ),
        child: Column(children: children),
      );
}
