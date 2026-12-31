import 'package:flutter/material.dart';

import '../../../../shared/app_colors.dart';
import '../../utils/plan_vista.dart';
import 'cuadros_productos.dart';

/// La tarjeta de un plan, la misma al elegirlo y al pagarlo o renovarlo. Elegida, muestra todo lo que incluye.
class TarjetaPlan extends StatelessWidget {
  const TarjetaPlan({
    super.key,
    required this.plan,
    required this.resumen,
    required this.ancho,
    required this.elegido,
    required this.abierta,
    this.sello,
    this.onElegir,
  });

  final PlanVista plan;
  final String resumen;
  final double ancho;
  final bool elegido;

  /// Muestra lo que incluye aunque no esté elegido (en columnas, donde hay espacio para todos).
  final bool abierta;
  final String? sello;

  /// Sin él la tarjeta solo se lee: no se toca ni lleva la marca de selección.
  final VoidCallback? onElegir;

  static const _margen = 20.0, _borde = 2.5;
  static const _duracion = Duration(milliseconds: 180);

  @override
  Widget build(BuildContext context) {
    final duracion = MediaQuery.disableAnimationsOf(context) ? Duration.zero : _duracion;
    return Semantics(
      button: onElegir != null,
      selected: onElegir == null ? null : elegido,
      enabled: onElegir == null ? null : plan.cabe,
      child: AnimatedContainer(
        duration: duracion,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: elegido ? AppColors.kBlue : AppColors.kCardBorder, width: _borde),
          boxShadow: elegido
              ? const [BoxShadow(color: Color(0x334F46E5), blurRadius: 24, offset: Offset(0, 10))]
              : const [BoxShadow(color: Color(0x0F0F172A), blurRadius: 10, offset: Offset(0, 3))],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: plan.cabe ? onElegir : null,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(_margen),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _encabezado(context),
                const SizedBox(height: 16),
                if (plan.precio != null) ...[_precio(plan.precio!), const SizedBox(height: 18)],
                Text('${plan.productos} productos',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.kTextPrimary)),
                const SizedBox(height: 8),
                CuadrosProductos(cantidad: plan.productos, ancho: ancho - 2 * (_margen + _borde), vivo: elegido),
                if (!plan.cabe) _noCabe(),
                AnimatedSize(
                  duration: duracion,
                  alignment: Alignment.topCenter,
                  curve: Curves.easeOut,
                  child: elegido || abierta ? _incluye() : const SizedBox(width: double.infinity),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _encabezado(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // en columnas todas guardan el lugar del sello, para que nombres y precios queden a la misma altura
            if (sello != null || abierta) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: sello == null ? null : AppColors.kBlue, borderRadius: BorderRadius.circular(99)),
                child: Text(sello ?? '', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
              const SizedBox(height: 10),
            ],
            Text(plan.nombre,
                style: const TextStyle(
                    fontSize: 22, height: 1.15, letterSpacing: -0.3, fontWeight: FontWeight.w900, color: AppColors.kTextPrimary)),
            const SizedBox(height: 3),
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: abierta ? MediaQuery.textScalerOf(context).scale(14) * 1.35 * 2 : 0),
              child: Text(resumen, style: const TextStyle(fontSize: 14, height: 1.35, color: AppColors.kTextSecondary)),
            ),
          ]),
        ),
        if (onElegir != null) ...[
          const SizedBox(width: 12),
          Icon(
            elegido ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 28,
            color: elegido ? AppColors.kBlue : const Color(0xFFCBD5E1),
          ),
        ],
      ]);

  Widget _precio(String precio) => Text.rich(
        TextSpan(children: [
          TextSpan(
            text: precio,
            style: const TextStyle(fontSize: 30, height: 1.1, letterSpacing: -0.6, fontWeight: FontWeight.w900),
          ),
          const TextSpan(text: ' al mes', style: TextStyle(fontSize: 14, color: AppColors.kTextSecondary)),
        ]),
        style: TextStyle(color: elegido ? AppColors.kBlue : AppColors.kTextPrimary),
      );

  Widget _incluye() => Padding(
        padding: const EdgeInsets.only(top: 18),
        child: Column(children: [
          for (final frase in plan.incluye)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(Icons.check, size: 18, color: AppColors.kBlue),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(frase, style: const TextStyle(fontSize: 14, height: 1.4, color: AppColors.kTextPrimary)),
                ),
              ]),
            ),
        ]),
      );

  Widget _noCabe() => Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Text(
          ['Tu menú no cabe en este plan.', ...plan.excesos].join('\n'),
          style: const TextStyle(fontSize: 13, height: 1.5, fontWeight: FontWeight.w600, color: AppColors.kTextPrimary),
        ),
      );
}
