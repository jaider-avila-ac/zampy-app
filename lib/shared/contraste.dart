import 'package:flutter/painting.dart';

const _oscuro = Color(0xFF1A1A1A);
const _minimo = 3.5; // contraste desde el que las letras blancas se leen bien

/// El color de las letras que van encima de [fondo]: blanco, u oscuro si el fondo es muy claro (equivale a
/// utils/contraste.js).
Color textoSobre(Color fondo) =>
    1.05 / (fondo.computeLuminance() + 0.05) >= _minimo ? const Color(0xFFFFFFFF) : _oscuro;
