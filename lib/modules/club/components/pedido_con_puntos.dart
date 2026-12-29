import 'package:flutter/material.dart' hide MenuTheme;
import 'package:go_router/go_router.dart';

import '../../menu/public/components/hoja_menu.dart';
import '../../menu/public/models/public_menu_model.dart';
import '../../orders/utils/formato.dart';
import '../hooks/use_club.dart';
import '../models/puntos_cuenta.dart';
import 'hoja_puntos.dart';
import 'sumar_puntos.dart';
import 'tarjeta_puntos.dart';

/// Lo que el mesero le anotó al cliente y los puntos que le da (equivale a PedidoConPuntos.jsx).
class PedidoConPuntos extends StatelessWidget {
  const PedidoConPuntos({super.key, required this.theme, required this.cuenta, required this.ctrl, required this.onSumar});

  final MenuTheme theme;
  final PuntosCuenta cuenta;
  final UseClub ctrl;
  final Future<void> Function() onSumar;

  @override
  Widget build(BuildContext context) {
    final t = theme;
    final socio = ctrl.club?.socio;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 56, 16, 24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 448),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: t.surface,
            border: Border.all(color: t.border),
            borderRadius: BorderRadius.circular(t.cardRadius.clamp(0, 24)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (cuenta.logoUrl != null)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(cuenta.logoUrl!,
                          width: 64, height: 64, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink()),
                    ),
                  ),
                ),
              Text(cuenta.negocio,
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: t.text)),
              Text('Lo que pediste en ${cuenta.mesa}',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: t.textMuted)),
              const SizedBox(height: 20),
              Divider(height: 1, color: t.border),
              const SizedBox(height: 12),
              for (final l in cuenta.pedido)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(child: Text('${l.cantidad} × ${l.nombre}', style: TextStyle(fontSize: 14, color: t.text))),
                    const SizedBox(width: 12),
                    Text(precio(l.total), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: t.text)),
                  ]),
                ),
              const SizedBox(height: 12),
              Divider(height: 1, color: t.border),
              const SizedBox(height: 20),
              SumarPuntos(theme: t, cuenta: cuenta, ctrl: ctrl, onSumar: onSumar),
              if (cuenta.estado == EstadoPuntos.mia && socio != null) ...[
                const SizedBox(height: 20),
                TarjetaPuntos(theme: t, negocio: cuenta.negocio, socio: socio),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => abrirHojaMenu<void>(context, HojaPuntos(ctrl: ctrl, theme: t, negocio: cuenta.negocio)),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(46),
                    foregroundColor: t.text,
                    side: BorderSide(color: t.border),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(t.buttonRadius.clamp(0, 24))),
                  ),
                  child: const Text('Ver mis premios', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => context.push('/menu/${cuenta.menuSlug}'),
                style: TextButton.styleFrom(minimumSize: const Size(0, 44), foregroundColor: t.textMuted),
                child: const Text('Ver el menú', style: TextStyle(fontWeight: FontWeight.w600, decoration: TextDecoration.underline)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
