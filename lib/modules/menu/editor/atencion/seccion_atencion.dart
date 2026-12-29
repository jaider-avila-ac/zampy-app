import 'package:flutter/material.dart';

/// Las secciones donde se atiende el día a día. Un pedido está en Cocina mientras falte entregarlo y después en
/// Historial: nunca en las dos. Meseros y cocina se invitan en Colaboradores.
enum SeccionAtencion {
  cocina('Cocina', Icons.soup_kitchen_outlined),
  historial('Historial', Icons.history),
  mesas('Mesas y QR', Icons.qr_code_2, conMesas: true),
  cuentas('Cuentas', Icons.receipt_long_outlined, conMesas: true);

  const SeccionAtencion(this.titulo, this.icono, {this.conMesas = false});

  final String titulo;
  final IconData icono;
  final bool conMesas; // solo si el plan trae mesas

  static SeccionAtencion deRuta(String? nombre) =>
      values.where((s) => s.name == nombre).firstOrNull ?? SeccionAtencion.cocina;
}

/// Cómo se llama todo esto en el panel: sin mesas en el plan, no se nombran.
String nombreAtencion({required bool atiendeMesas}) => atiendeMesas ? 'Cocina, mesas y pedidos' : 'Cocina y pedidos';
