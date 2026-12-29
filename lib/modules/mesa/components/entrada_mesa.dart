import 'package:flutter/material.dart';

import '../models/mesa_cliente.dart';
import 'entrar_form.dart';
import 'pantalla_mesa.dart';
import 'solicitar_acceso.dart';

/// Lo que ve quien escanea y todavía no está (o ya no está) en la mesa. [usuario]: el nombre de quien tiene la sesión
/// abierta, o null.
class EntradaMesa extends StatelessWidget {
  const EntradaMesa({super.key, required this.qr, required this.mesa, required this.seCerro, required this.usuario, required this.onEntrar});

  final String qr;
  final MesaCliente mesa;
  final bool seCerro;
  final String? usuario;
  final Future<void> Function(String? nombre) onEntrar;

  Widget _pantalla(String titulo, String texto, {IconData? icono, Widget? child}) => PantallaMesa(
      negocio: mesa.negocio, mesa: mesa.mesa, logoUrl: mesa.logoUrl, icono: icono, titulo: titulo, texto: texto, child: child);

  @override
  Widget build(BuildContext context) {
    if (seCerro) return _pantalla('La mesa ya se cerró', 'Gracias por tu visita. Si necesitas algo más, habla con el mesero.');
    final nombre = usuario;
    return switch (mesa.estado) {
      EstadoMesa.disponible => _pantalla(
          nombre == null ? '¿Cómo te llamas?' : (nombre.isEmpty ? 'Hola' : 'Hola, $nombre'),
          nombre == null ? 'Así se sabe qué pidió cada quien.' : 'Mira el menú y pide desde aquí.',
          child: EntrarForm(registrado: nombre != null, onEntrar: onEntrar),
        ),
      EstadoMesa.completa => _pantalla('La mesa ya está completa', 'Habla con el mesero.', icono: Icons.groups_outlined),
      EstadoMesa.retirado => _pantalla(
          'Ya no estás en esta mesa', 'El mesero retiró este celular. Si fue un error, habla con el mesero.',
          icono: Icons.person_off_outlined),
      _ => _pantalla('Esta mesa no está disponible', 'Pídele al mesero que la active para ver el menú y pedir.',
          icono: Icons.door_front_door_outlined, child: SolicitarAcceso(qr: qr)),
    };
  }
}
