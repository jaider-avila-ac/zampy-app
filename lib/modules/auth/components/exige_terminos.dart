import 'package:flutter/material.dart';

import '../../../context/auth_context.dart';
import '../../../services/profile_service.dart';
import 'formulario_terminos.dart';

/// Quien ya tenía cuenta los acepta una sola vez; hasta entonces tapa la app, sin perder lo que tenía abierto
/// (equivale a ExigeTerminos.jsx).
class ExigeTerminos extends StatelessWidget {
  const ExigeTerminos({super.key, required this.auth, required this.child});

  final AuthContext auth;
  final Widget child;

  Future<void> _aceptar() async {
    await ProfileService.aceptarTerminos();
    await auth.updateUser({'requiereTerminos': false});
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: auth,
        builder: (context, _) {
          final tapar = auth.isLoggedIn && auth.requiereTerminos;
          return Stack(
            children: [
              ExcludeFocus(excluding: tapar, child: child),
              if (tapar)
                Positioned.fill(
                  child: BlockSemantics(
                    child: Material(
                      color: Colors.white,
                      child: SafeArea(
                        child: Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(24),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 440),
                              child: FormularioTerminos(
                                titulo: 'Antes de seguir',
                                texto: 'Necesitamos que aceptes nuestros Términos y la Política de privacidad. '
                                    'Solo te lo pedimos una vez.',
                                boton: 'Continuar',
                                onAceptar: _aceptar,
                                salida: 'Cerrar sesión',
                                onSalir: auth.logout,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      );
}
