import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../context/auth_context.dart';
import '../../../services/auth_redirect.dart';
import '../../../services/google_auth_service.dart';
import '../../../shared/app_colors.dart';
import 'formulario_terminos.dart';
import 'google_icon.dart';

/// Entra con Google. Si la cuenta es nueva y no traía la casilla marcada, la pide antes de crearla.
class BotonGoogle extends StatefulWidget {
  const BotonGoogle({super.key, this.deshabilitado = false, this.aceptaTerminos = false});

  final bool deshabilitado;

  /// Ya marcó la casilla en esta pantalla.
  final bool aceptaTerminos;

  @override
  State<BotonGoogle> createState() => _BotonGoogleState();
}

class _BotonGoogleState extends State<BotonGoogle> {
  bool _ocupado = false;

  Future<void> _entrar() async {
    setState(() => _ocupado = true);
    try {
      final ok = await GoogleAuthService.signIn(
        context.read<AuthContext>(),
        aceptaTerminos: widget.aceptaTerminos,
        pedirTerminos: () async => mounted && await pedirTerminos(context),
      );
      if (ok && mounted) context.go(AuthRedirect.consume() ?? '/');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.kTextPrimary,
            side: const BorderSide(color: AppColors.kCardBorder, width: 1.5),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            padding: const EdgeInsets.symmetric(vertical: 13),
          ),
          onPressed: widget.deshabilitado || _ocupado ? null : _entrar,
          child: _ocupado
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GoogleIcon(size: 18),
                    SizedBox(width: 10),
                    Text('Continuar con Google', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  ],
                ),
        ),
      );
}

/// Devuelve true si marca la casilla y sigue.
Future<bool> pedirTerminos(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
          child: FormularioTerminos(
            titulo: 'Falta un paso para crear tu cuenta',
            texto: 'Todavía no tienes cuenta en Zammpy con ese correo de Google. '
                'Para crearla necesitamos tu autorización.',
            boton: 'Crear mi cuenta',
            onAceptar: () async => Navigator.pop(ctx, true),
            salida: 'Cancelar',
            onSalir: () => Navigator.pop(ctx, false),
          ),
        ),
      ),
    ) ??
    false;
