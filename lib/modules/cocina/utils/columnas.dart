import 'package:flutter/material.dart';

/// Las columnas del tablero, en el orden en que avanza un pedido.
class ColumnaTablero {
  const ColumnaTablero({
    required this.estado,
    required this.titulo,
    required this.vacio,
    this.boton,
    this.icono,
    this.siguiente,
    this.anterior,
    this.desplegados = false,
  });

  final String estado;
  final String titulo;
  final String vacio;
  final String? boton;
  final IconData? icono;
  final String? siguiente; // a dónde pasa con su botón
  final String? anterior; // a dónde vuelve si se marcó por error
  final bool desplegados; // sus pedidos empiezan mostrando lo que llevan; los demás, contraídos
}

const columnasTablero = [
  ColumnaTablero(
    estado: 'pendiente',
    titulo: 'Nuevos',
    vacio: 'No hay pedidos nuevos',
    boton: 'Empezar',
    icono: Icons.soup_kitchen_outlined,
    siguiente: 'en_proceso',
    desplegados: true,
  ),
  ColumnaTablero(
    estado: 'en_proceso',
    titulo: 'Preparando',
    vacio: 'Nada preparándose',
    boton: 'Listo',
    icono: Icons.check,
    siguiente: 'listo',
  ),
  ColumnaTablero(estado: 'listo', titulo: 'Listos', vacio: 'Nada por entregar', anterior: 'en_proceso'),
];

const _demoraMin = 20;

/// Cuánto lleva esperando un pedido y si ya es demasiado.
({String texto, bool demorado}) espera(DateTime? creadoEn, DateTime ahora) {
  final min = creadoEn == null ? 0 : ahora.difference(creadoEn).inMinutes.clamp(0, 1 << 31);
  final horas = min ~/ 60;
  final texto = horas > 0 ? '$horas h ${min % 60} min' : (min > 0 ? '$min min' : 'Ahora');
  return (texto: texto, demorado: min >= _demoraMin);
}
