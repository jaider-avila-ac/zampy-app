import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../../orders/models/mesa.dart';

/// Lo que el mesero necesita saber de la mesa de un vistazo, en una línea.
String situacionMesa(Mesa m) {
  if (m.abiertaPorOtro) return 'La atiende ${m.atendidaPor ?? 'otro mesero'}';
  if (m.pedidosListos > 0) return '${cuantosPedidos(m.pedidosListos)} ${m.pedidosListos == 1 ? 'listo' : 'listos'}';
  if (m.pedidosActivos > 0) return '${cuantosPedidos(m.pedidosActivos)} por entregar';
  return m.ocupada ? 'Cuenta abierta' : 'Libre';
}

/// Una mesa: tocarla la abre; con el QR bloqueado, un botón lo activa sin entrar. La que atiende otro no se puede abrir.
class MesaCard extends StatelessWidget {
  const MesaCard({
    super.key,
    required this.mesa,
    this.elegida = false,
    this.pideAcceso = false,
    this.activando = false,
    required this.onElegir,
    required this.onActivar,
  });

  final Mesa mesa;
  final bool elegida;
  final bool pideAcceso;
  final bool activando;
  final VoidCallback onElegir;
  final VoidCallback onActivar;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: elegida || pideAcceso ? AppColors.kBlue : AppColors.kCardBorder, width: elegida ? 2 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
              onTap: mesa.abiertaPorOtro ? null : onElegir,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(mesa.nombre,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, height: 1.2, color: AppColors.kTextPrimary)),
                    const SizedBox(height: 6),
                    _Situacion(mesa),
                  ],
                ),
              ),
            ),
            _pieQr(),
          ],
        ),
      );

  Widget _pieQr() {
    final qr = mesa.qrActivo;
    if (qr != null) {
      return _Pie(icono: Icons.qr_code, texto: '${qr.personas} de ${qr.cupo} con QR', color: const Color(0xFF4338CA));
    }
    return Semantics(
      button: true,
      label: 'Activar QR de ${mesa.nombre}',
      child: _Pie(
        icono: pideAcceso ? Icons.notifications_outlined : Icons.qr_code,
        texto: pideAcceso ? 'Piden acceso' : 'Activar QR',
        color: pideAcceso ? Colors.white : const Color(0xFF334155),
        fondo: pideAcceso ? AppColors.kBlue : null,
        cargando: activando,
        onTap: activando ? null : onActivar,
      ),
    );
  }
}

class _Situacion extends StatelessWidget {
  const _Situacion(this.mesa);

  final Mesa mesa;

  @override
  Widget build(BuildContext context) {
    final ajena = mesa.abiertaPorOtro;
    final paraLlevar = !ajena && mesa.pedidosListos > 0; // la cocina ya terminó: es lo primero que debe ver
    final icono = ajena
        ? Icons.lock_outline
        : paraLlevar
            ? Icons.room_service_outlined
            : mesa.pedidosActivos > 0
                ? Icons.assignment_outlined
                : null;
    final color = paraLlevar
        ? Colors.white
        : mesa.ocupada && !ajena
            ? AppColors.kTextPrimary
            : const Color(0xFF64748B);
    return Container(
      padding: paraLlevar ? const EdgeInsets.symmetric(horizontal: 10, vertical: 4) : EdgeInsets.zero,
      decoration: BoxDecoration(color: paraLlevar ? AppColors.kBlue : null, borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icono != null) ...[Icon(icono, size: 16, color: color), const SizedBox(width: 6)],
        Flexible(
          child: Text(situacionMesa(mesa),
              style: TextStyle(
                  fontSize: 14, fontWeight: mesa.ocupada && !ajena ? FontWeight.w700 : FontWeight.w400, color: color)),
        ),
      ]),
    );
  }
}

/// La franja de abajo: cómo está el QR, o el botón para activarlo.
class _Pie extends StatelessWidget {
  const _Pie({required this.icono, required this.texto, required this.color, this.fondo, this.cargando = false, this.onTap});

  final IconData icono;
  final String texto;
  final Color color;
  final Color? fondo;
  final bool cargando;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Ink(
        decoration: BoxDecoration(color: fondo, border: const Border(top: BorderSide(color: Color(0xFFF1F5F9)))),
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(children: [
              cargando
                  ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: color))
                  : Icon(icono, size: 16, color: color),
              const SizedBox(width: 8),
              Flexible(
                  child: Text(texto, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color))),
            ]),
          ),
        ),
      );
}
