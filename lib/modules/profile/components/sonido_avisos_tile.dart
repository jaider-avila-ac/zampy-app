import 'package:flutter/material.dart';

import '../../../services/sonido_avisos.dart';
import 'ajuste_interruptor.dart';

/// Enciende o apaga el sonido de los avisos en este dispositivo.
class SonidoAvisosTile extends StatefulWidget {
  const SonidoAvisosTile({super.key});

  @override
  State<SonidoAvisosTile> createState() => _SonidoAvisosTileState();
}

class _SonidoAvisosTileState extends State<SonidoAvisosTile> {
  @override
  Widget build(BuildContext context) => AjusteInterruptor(
        icono: Icons.volume_up_outlined,
        titulo: 'Sonar cuando llegue un pedido o un aviso',
        explicacion: 'Solo cambia en este dispositivo. Al encenderlo suena una vez, para que lo pruebes.',
        encendido: SonidoAvisos.activo,
        onCambiar: (activo) {
          SonidoAvisos.cambiar(activo);
          setState(() {});
        },
      );
}
