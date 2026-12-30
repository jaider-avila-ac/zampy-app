import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';

/// Cómo se le muestra a la persona el estado de su suscripción: nunca el código del servidor
/// (equivale a estadosSuscripcion.js).
class EstadoSuscripcion {
  const EstadoSuscripcion(this.nombre, this.icono, {this.fondo = AppColors.kBlue, this.texto = Colors.white});

  final String nombre;
  final IconData icono;
  final Color fondo;
  final Color texto;

  static const _alerta = Color(0xFFFCD34D); // siempre con texto oscuro
  static const _apagado = Color(0xFF475569);

  static const _estados = {
    'WAITING_ACTIVATION': EstadoSuscripcion('Activando', Icons.autorenew),
    'TRIAL': EstadoSuscripcion('Prueba gratis', Icons.schedule),
    'ACTIVE': EstadoSuscripcion('Activa', Icons.check_circle_outline),
    'TRIAL_REMINDER':
        EstadoSuscripcion('Prueba por vencer', Icons.schedule, fondo: _alerta, texto: AppColors.kTextPrimary),
    'PAYMENT_REMINDER': EstadoSuscripcion('Por vencer', Icons.schedule, fondo: _alerta, texto: AppColors.kTextPrimary),
    'PAST_DUE':
        EstadoSuscripcion('Vencida, renuévala', Icons.autorenew, fondo: _alerta, texto: AppColors.kTextPrimary),
    'SUSPENDED': EstadoSuscripcion('Suspendida', Icons.pause_circle_outline, fondo: _apagado),
    'CANCELED': EstadoSuscripcion('Cancelada', Icons.cancel_outlined, fondo: _apagado),
  };

  /// [esPrueba]: el plan es la prueba gratis, que el servidor manda con los mismos estados que un plan pagado.
  static EstadoSuscripcion de(String? codigo, {bool esPrueba = false}) {
    final efectivo = switch (codigo) {
      'ACTIVE' when esPrueba => 'TRIAL',
      'PAYMENT_REMINDER' when esPrueba => 'TRIAL_REMINDER',
      'CANCELLED' => 'CANCELED',
      _ => codigo,
    };
    return _estados[efectivo] ?? const EstadoSuscripcion('Sin plan', Icons.remove_circle_outline, fondo: _apagado);
  }
}

/// La etiqueta redonda con el estado.
class EtiquetaEstado extends StatelessWidget {
  const EtiquetaEstado(this.estado, {super.key});

  final EstadoSuscripcion estado;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: estado.fondo, borderRadius: BorderRadius.circular(99)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(estado.icono, size: 13, color: estado.texto),
          const SizedBox(width: 4),
          Text(estado.nombre, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: estado.texto)),
        ]),
      );
}

/// Nombre corto del plan a partir de su código, donde no llega el nombre completo.
String nombreDelPlan(String? codigo) => switch (codigo) {
      'trial' => 'Prueba gratis',
      'basico' => 'Básico',
      'avanzado' => 'Avanzado',
      'premium' => 'Premium',
      null || '' => 'Sin plan',
      _ => codigo,
    };
