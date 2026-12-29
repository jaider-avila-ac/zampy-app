import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../../orders/models/cuenta_mesa.dart';
import '../../orders/utils/estado_pedido.dart';

// Estados de una ronda en la vista del mesero: igual que los de un pedido, pero "Entregado" resaltado en índigo
// relleno (ya salió a la mesa) — como en React: bg-indigo-600 text-white.

EstadoVista estadoRonda(String estado) => estado == 'entregado'
    ? const EstadoVista('Entregado', Colors.white, AppColors.kBlue, AppColors.kBlue)
    : estadoPedido(estado);

const _prioridad = {'listo': 0, 'pendiente': 1, 'en_proceso': 1, 'entregado': 2, 'cancelado': 3};

/// Primero lo que hay que llevar a la mesa, luego lo que falta y al final lo resuelto; en cada grupo, como llegaron.
List<RondaCuenta> enOrdenDeAtencion(List<RondaCuenta> rondas) => [
      for (var p = 0; p <= 3; p++) ...rondas.where((r) => (_prioridad[r.estado] ?? 3) == p),
    ];
