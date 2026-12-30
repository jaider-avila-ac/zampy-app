import 'package:flutter/material.dart';

/// Error de las pantallas de cuenta.
class ErrorAuth extends StatelessWidget {
  const ErrorAuth(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFEE2E2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Text(
        texto,
        style: const TextStyle(fontSize: 13, color: Color(0xFF991B1B)),
      ),
    );
  }
}
