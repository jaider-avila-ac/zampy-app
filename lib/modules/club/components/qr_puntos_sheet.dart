import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../context/notificacion_context.dart';
import '../../../services/club_service.dart';
import '../../../shared/app_colors.dart';
import '../../../shared/enlaces.dart';
import '../../orders/components/comun/hoja_formulario.dart';
import '../../orders/hooks/eventos_pedidos.dart';
import '../../orders/models/cuenta_mesa.dart';
import '../models/puntos_cuenta.dart';

/// Lo que el mesero le muestra al cliente que no pidió desde su celular. Cuando lo escanea y suma, avisa solo.
class QrPuntosSheet extends StatefulWidget {
  const QrPuntosSheet({super.key, required this.menu, required this.cuenta});

  final String menu;
  final String cuenta;

  @override
  State<QrPuntosSheet> createState() => _QrPuntosSheetState();
}

class _QrPuntosSheetState extends State<QrPuntosSheet> {
  late final EventosPedidos _eventos;
  bool _sumados = false;

  @override
  void initState() {
    super.initState();
    _eventos = EventosPedidos(context.read<NotificacionContext>(), widget.menu, () async {
      final c = PuntosCuenta.fromJson(await ClubService.puntosDeCuenta(widget.cuenta));
      if (mounted) setState(() => _sumados = c.estado != EstadoPuntos.disponible);
    });
  }

  @override
  void dispose() {
    _eventos.cerrar();
    super.dispose();
  }

  static const _texto = TextStyle(fontSize: 14, height: 1.4, color: Color(0xFF475569));

  @override
  Widget build(BuildContext context) => HojaFormulario(
        titulo: 'Puntos para el cliente',
        children: _sumados
            ? [
                const Icon(Icons.check_circle_outline, size: 52, color: AppColors.kBlue),
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: const Text('El cliente ya tiene sus puntos',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.kTextPrimary)),
                ),
                const SizedBox(height: 20),
                BotonGuardar(texto: 'Listo', guardando: false, onPressed: () => Navigator.pop(context)),
              ]
            : [
                const Text('Pídele al cliente que lo escanee con la cámara de su celular.',
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Color(0xFF334155))),
                const SizedBox(height: 12),
                Center(
                  child: QrImageView(
                    data: enlacePuntos(widget.cuenta),
                    size: 256,
                    backgroundColor: Colors.white,
                    semanticsLabel: 'Código QR de puntos',
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                    'Verá lo que pidió y sumará sus puntos. Sirve para una sola persona, hasta un día después de cerrar la cuenta.',
                    textAlign: TextAlign.center,
                    style: _texto),
              ],
      );
}

/// Muestra el QR de puntos de una cuenta; nada si no hay puntos por entregar.
class BotonQrPuntos extends StatelessWidget {
  const BotonQrPuntos({super.key, required this.menu, required this.cuenta});

  final String menu;
  final CuentaMesa? cuenta;

  @override
  Widget build(BuildContext context) {
    final c = cuenta;
    if (c == null || !c.qrDePuntos) return const SizedBox.shrink();
    return OutlinedButton.icon(
      onPressed: () => abrirHoja<void>(context, QrPuntosSheet(menu: menu, cuenta: c.codigo)),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.kTextPrimary,
        side: const BorderSide(color: Color(0xFFCBD5E1)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: const Icon(Icons.qr_code_2, size: 18),
      label: const Text('QR de puntos para el cliente'),
    );
  }
}
