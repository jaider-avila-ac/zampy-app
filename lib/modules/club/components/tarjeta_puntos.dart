import 'package:flutter/material.dart' hide MenuTheme;
import 'package:flutter_svg/flutter_svg.dart';

import '../../../shared/contraste.dart';
import '../../menu/public/models/public_menu_model.dart';
import '../../orders/utils/formato.dart';
import '../models/club.dart';

/// La tarjeta de puntos del cliente en un negocio, con el color principal de su menú (equivale a TarjetaPuntos.jsx).
/// Las medidas son partes de su ancho para que conserve las proporciones. Sin [socio] es la muestra para quien no se
/// ha unido.
class TarjetaPuntos extends StatelessWidget {
  const TarjetaPuntos({super.key, required this.theme, required this.negocio, this.socio});

  final MenuTheme theme;
  final String negocio;
  final Socio? socio;

  static const _proporcion = 856 / 540;
  static const _logo = 2231.64 / 384.39;

  @override
  Widget build(BuildContext context) {
    final s = socio;
    final puntos = s?.puntos ?? 0;
    final tinta = textoSobre(theme.primary);
    final filtro = ColorFilter.mode(tinta, BlendMode.srcIn);
    final vence = s?.venceEn;

    return Semantics(
      image: true,
      excludeSemantics: true,
      label: 'Tarjeta de puntos de $negocio: ${s == null ? 'sin puntos todavía' : '${s.nombre}, ${textoPuntos(puntos)}'}',
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 384),
          child: AspectRatio(
            aspectRatio: _proporcion,
            child: MediaQuery.withNoTextScaling(
              child: LayoutBuilder(builder: (context, espacio) {
                final u = espacio.maxWidth / 100;
                TextStyle letra(double tamano, FontWeight peso, {double alto = 1.25}) =>
                    TextStyle(fontSize: tamano * u, fontWeight: peso, height: alto, color: tinta);
                return ClipRRect(
                  borderRadius: BorderRadius.circular(4.5 * u),
                  child: ColoredBox(
                    color: theme.primary,
                    child: Stack(fit: StackFit.expand, children: [
                      SvgPicture.asset('assets/tarjetas/fondo-tarjeta-puntos.svg', fit: BoxFit.fill, colorFilter: filtro),
                      Padding(
                        padding: EdgeInsets.all(6 * u),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Expanded(
                                child: Text(negocio,
                                    maxLines: 2, overflow: TextOverflow.ellipsis, style: letra(5.2, FontWeight.w700)),
                              ),
                              SizedBox(width: 4 * u),
                              Padding(
                                padding: EdgeInsets.only(top: 0.6 * u),
                                child: SvgPicture.asset('assets/logos/imagotipo-blanco-zammpy.svg',
                                    height: 4.8 * u, width: 4.8 * u * _logo, colorFilter: filtro),
                              ),
                            ]),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(numero(puntos), style: letra(11, FontWeight.w900, alto: 1)),
                                    SizedBox(width: 2 * u),
                                    Text(puntos == 1 ? 'punto' : 'puntos', style: letra(4.4, FontWeight.w600, alto: 1)),
                                  ]),
                            ),
                            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                              Expanded(
                                child: Text(s?.nombre ?? 'Aquí va tu nombre',
                                    maxLines: 3, overflow: TextOverflow.ellipsis, style: letra(4.4, FontWeight.w600)),
                              ),
                              if (puntos > 0 && vence != null) ...[
                                SizedBox(width: 4 * u),
                                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                                  Text('Válidos hasta', style: letra(3.4, FontWeight.w400)),
                                  Text(fechaCorta(fechaIso(vence.toLocal())), style: letra(3.8, FontWeight.w700)),
                                ]),
                              ],
                            ]),
                          ],
                        ),
                      ),
                    ]),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
