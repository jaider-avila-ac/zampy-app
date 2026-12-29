import 'dart:async';

import 'package:flutter/material.dart';

import '../../../services/mesa_cliente_service.dart';
import '../../../shared/app_colors.dart';
import 'accion_pantalla.dart';

/// Pedirle al mesero que active la mesa.
class SolicitarAcceso extends StatefulWidget {
  const SolicitarAcceso({super.key, required this.qr});

  final String qr;

  @override
  State<SolicitarAcceso> createState() => _SolicitarAccesoState();
}

class _SolicitarAccesoState extends State<SolicitarAcceso> {
  static const _espera = Duration(minutes: 1); // el servidor avisa al mesero una vez por minuto
  Timer? _reloj; // mientras corre, ya se avisó

  @override
  void dispose() {
    _reloj?.cancel();
    super.dispose();
  }

  Future<void> _solicitar() async {
    await MesaClienteService.solicitar(widget.qr);
    if (mounted) setState(() => _reloj = Timer(_espera, () => setState(() => _reloj = null)));
  }

  @override
  Widget build(BuildContext context) => _reloj == null
      ? AccionPantalla(texto: 'Solicitar acceso', icono: Icons.notifications_active_outlined, accion: _solicitar)
      : Semantics(
          liveRegion: true,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.kBlue, borderRadius: BorderRadius.circular(12)),
            child: const Column(children: [
              Text('Ya le avisamos al mesero.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
              Text('Esta pantalla se abre sola cuando active la mesa.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white)),
            ]),
          ),
        );
}
