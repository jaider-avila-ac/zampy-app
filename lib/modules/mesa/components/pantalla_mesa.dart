import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/app_colors.dart';

/// El marco de lo que se ve al abrir un código antes de llegar al menú: el negocio, la mesa, un mensaje y lo que se
/// puede hacer (equivale a PantallaMesa.jsx).
class PantallaMesa extends StatelessWidget {
  const PantallaMesa({super.key, this.negocio, this.mesa, this.logoUrl, this.icono, required this.titulo, this.texto, this.child});

  final String? negocio;
  final String? mesa;
  final String? logoUrl;
  final IconData? icono;
  final String titulo;
  final String? texto;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.kBgPage,
        body: SafeArea(
          child: Stack(children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 440),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (mesa != null) _Negocio(negocio: negocio ?? '', mesa: mesa!, logoUrl: logoUrl),
                      if (icono != null) ...[Icon(icono, size: 32, color: AppColors.kBlue), const SizedBox(height: 12)],
                      Text(titulo,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.kTextPrimary)),
                      if (texto != null) ...[
                        const SizedBox(height: 8),
                        Text(texto!,
                            textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, height: 1.4, color: Color(0xFF475569))),
                      ],
                      if (child != null) ...[const SizedBox(height: 24), child!],
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Volver',
              onPressed: () => context.canPop() ? context.pop() : context.go('/'),
              icon: const Icon(Icons.arrow_back, color: AppColors.kTextPrimary),
            ),
          ]),
        ),
      );
}

class _Negocio extends StatelessWidget {
  const _Negocio({required this.negocio, required this.mesa, this.logoUrl});

  final String negocio;
  final String mesa;
  final String? logoUrl;

  @override
  Widget build(BuildContext context) => Column(children: [
        if (logoUrl != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(logoUrl!, width: 80, height: 80, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink()),
          ),
          const SizedBox(height: 12),
        ],
        Text(negocio,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
        Text(mesa,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.kTextPrimary)),
        const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Divider(height: 1, color: Color(0xFFE2E8F0))),
      ]);
}

/// Mientras llega la respuesta del servidor.
class CargandoMesa extends StatelessWidget {
  const CargandoMesa({super.key});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(backgroundColor: AppColors.kBgPage, body: Center(child: CircularProgressIndicator()));
}
