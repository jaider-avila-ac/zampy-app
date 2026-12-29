import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../shared/app_header.dart';
import '../../../components/layout/sidebar.dart';
import '../components/equipo.dart';

// Equivalente a src/modules/about/pages/AboutPage.jsx en React

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _goBack(BuildContext context) {
    if (GoRouter.of(context).canPop()) {
      GoRouter.of(context).pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (_, _) => _goBack(context),
      child: Scaffold(
      backgroundColor: Colors.white,
      drawer: const AppSidebar(),
      appBar: const AppHeader(title: 'Acerca de'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
        // En tablets/escritorio se centra con ancho máximo (como max-w-lg mx-auto en React)
        child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),

            // ── Logo ────────────────────────────────────────────────────────
            SvgPicture.asset(
              'assets/logos/imagotipo-indigo-zammpy.svg',
              height: 28,
              colorFilter: const ColorFilter.mode(
                  Color(0xFF4A37F2), BlendMode.srcIn),
            ),

            const SizedBox(height: 32),

            // ── Descripción ─────────────────────────────────────────────────
            _Paragraph(
              'Zammpy nació de una necesidad real que vimos una y otra vez: '
              'restaurantes y negocios que debían actualizar constantemente sus '
              'menús, promociones e información, pero dependían de procesos lentos, '
              'costosos o poco prácticos.',
            ),
            const SizedBox(height: 16),
            _Paragraph(
              'Creemos que la presencia digital ya no es un lujo, sino una necesidad, '
              'y que las experiencias interactivas pueden ayudar a los negocios a '
              'conectar mejor con sus clientes.',
            ),
            const SizedBox(height: 16),
            _Paragraph(
              'Zammpy es una plataforma sencilla, moderna y flexible para gestionar '
              'menús digitales y experiencias interactivas sin complicaciones.',
            ),

            const SizedBox(height: 40),

            const Equipo(),

            const SizedBox(height: 32),
            const Divider(color: Color(0xFFF1F5F9)),
            const SizedBox(height: 24),

            // ── Contacto ────────────────────────────────────────────────────
            _ContactRow(
              icon: Icons.phone_outlined,
              label: '+57 350 200 6159',
              onTap: () => _launch('tel:+573502006159'),
            ),
            const SizedBox(height: 20),
            _ContactRow(
              icon: Icons.mail_outline,
              label: 'zammpy.software@gmail.com',
              onTap: () => _launch('mailto:zammpy.software@gmail.com'),
            ),
            const SizedBox(height: 20),
            _ContactRow(
              icon: Icons.language_outlined,
              label: 'www.zammpy.com',
              onTap: () => _launch('https://www.zammpy.com'),
            ),

            const SizedBox(height: 32),
            const Divider(color: Color(0xFFF1F5F9)),
            const SizedBox(height: 20),

            // ── Legal ────────────────────────────────────────────────────────
            Row(
              children: [
                _LegalLink(
                  label: 'Términos y Condiciones',
                  onTap: () => _launch('https://www.zammpy.com/terminos-y-condiciones'),
                ),
                const SizedBox(width: 20),
                _LegalLink(
                  label: 'Política de Privacidad',
                  onTap: () => _launch('https://www.zammpy.com/privacidad'),
                ),
              ],
            ),
          ],
          ),
        ),
        ),
      ),
      ),  // Scaffold
    );    // PopScope
  }
}

// ── Widgets auxiliares ────────────────────────────────────────────────────────

class _Paragraph extends StatelessWidget {
  const _Paragraph(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF475569),
            height: 1.6),
      );
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.icon, required this.label, required this.onTap});
  final IconData   icon;
  final String     label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, size: 15, color: const Color(0xFF94A3B8)),
            const SizedBox(width: 12),
            Text(label,
                style: const TextStyle(
                    fontSize: 14, color: Color(0xFF475569))),
          ],
        ),
      );
}

class _LegalLink extends StatelessWidget {
  const _LegalLink({required this.label, required this.onTap});
  final String     label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Text(label,
            style: const TextStyle(
                fontSize: 12, color: Color(0xFF94A3B8))),
      );
}
