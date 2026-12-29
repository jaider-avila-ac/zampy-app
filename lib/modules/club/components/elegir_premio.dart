import 'package:flutter/material.dart' hide MenuTheme;

import '../../menu/public/models/public_menu_model.dart';
import '../../orders/utils/formato.dart';
import '../models/club.dart';

/// El premio que se puede enviar con un pedido de [total]: el elegido, si todavía cumple lo que pide el club.
String? premioPara(Club? club, String? elegido, num total) =>
    club != null && elegido != null && total > 0 && club.faltaPara(total) == 0 ? elegido : null;

/// Antes de enviar el pedido: los premios que ya le alcanzan, uno por pedido. Van con una compra: sin nada que pagar no
/// se ven, y por debajo de la mínima se dice cuánto falta.
class ElegirPremio extends StatelessWidget {
  const ElegirPremio({super.key, required this.theme, required this.club, required this.total, required this.elegido, required this.onElegir});

  final MenuTheme theme;
  final Club club;
  final num total;
  final String? elegido;
  final ValueChanged<String?> onElegir;

  @override
  Widget build(BuildContext context) {
    final t = theme;
    final premios = club.alcanzados;
    if (premios.isEmpty || total <= 0) return const SizedBox.shrink();
    final falta = club.faltaPara(total);
    final icono = Icon(Icons.card_giftcard, size: 20, color: t.primary);
    BoxDecoration caja({bool marcado = false}) => BoxDecoration(
          color: t.surfaceAlt,
          borderRadius: BorderRadius.circular(t.buttonRadius.clamp(0, 14)),
          border: Border.all(color: marcado ? t.primary : t.border, width: marcado ? 2 : 1),
        );

    if (falta > 0) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: caja(),
        child: Row(children: [
          icono,
          const SizedBox(width: 12),
          Expanded(
            child: Text('Agrega ${precio(falta)} más y podrás llevar un premio con tus puntos.',
                style: TextStyle(fontSize: 14, color: t.text)),
          ),
        ]),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: Text('Agrega un premio con tus ${textoPuntos(club.socio!.puntos)}',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.text)),
        ),
        for (final p in premios)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Semantics(
              container: true,
              button: true,
              checked: elegido == p.codigo,
              child: InkWell(
                onTap: () => onElegir(elegido == p.codigo ? null : p.codigo),
                borderRadius: BorderRadius.circular(t.buttonRadius.clamp(0, 14)),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: caja(marcado: elegido == p.codigo),
                  child: Row(children: [
                    icono,
                    const SizedBox(width: 12),
                    Expanded(child: Text(p.nombre, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: t.text))),
                    const SizedBox(width: 8),
                    Text(elegido == p.codigo ? 'Agregado' : textoPuntos(p.puntos),
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700, color: elegido == p.codigo ? t.primary : t.textMuted)),
                  ]),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
