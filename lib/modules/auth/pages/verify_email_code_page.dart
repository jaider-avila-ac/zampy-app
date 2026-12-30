import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../context/auth_context.dart';
import '../../../services/auth_redirect.dart';
import '../../../shared/app_colors.dart';
import '../components/auth_layout.dart';
import '../components/boton_auth.dart';
import '../components/campos_codigo.dart';
import '../components/error_auth.dart';
import '../hooks/use_verify_email_code.dart';

// Equivalente a src/modules/auth/pages/VerifyEmailCodePage.jsx en React
// Mismo diseño que el resto de auth: fondo blanco + logo (AuthLayout)

class VerifyEmailCodePage extends StatefulWidget {
  final String email;
  final bool fresh;

  const VerifyEmailCodePage({
    super.key,
    required this.email,
    this.fresh = false,
  });

  @override
  State<VerifyEmailCodePage> createState() => _VerifyEmailCodePageState();
}

class _VerifyEmailCodePageState extends State<VerifyEmailCodePage> {
  late final UseVerifyEmailCode _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = UseVerifyEmailCode(widget.email, fresh: widget.fresh);
    if (widget.email.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go('/register');
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _ctrl,
      child: _VerifyView(email: widget.email),
    );
  }
}

class _VerifyView extends StatelessWidget {
  const _VerifyView({required this.email});
  final String email;

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<UseVerifyEmailCode>();
    return AuthLayout(
      child: ctrl.verified
          ? const _Verificado()
          : _Formulario(ctrl: ctrl, email: email),
    );
  }
}

class _Formulario extends StatelessWidget {
  const _Formulario({required this.ctrl, required this.email});
  final UseVerifyEmailCode ctrl;
  final String email;

  static String _minutos(int s) =>
      '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    void verificar() => ctrl.submit(context.read<AuthContext>());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Verifica tu correo',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: AppColors.kTextPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Ingresa el código que enviamos a $email.',
          style: const TextStyle(fontSize: 14, color: AppColors.kTextSecondary),
        ),
        const SizedBox(height: 20),
        if (ctrl.error.isNotEmpty) ErrorAuth(ctrl.error),
        CamposCodigo(
          controllers: ctrl.controllers,
          focusNodes: ctrl.focusNodes,
          onCompleto: verificar,
        ),
        const SizedBox(height: 24),
        BotonAuth(
          label: 'Verificar cuenta',
          loading: ctrl.loading,
          onPressed: verificar,
        ),
        const SizedBox(height: 20),
        const Center(
          child: Text(
            'El código vence en 5 minutos. Revisa también el correo no deseado.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.kTextSecondary),
          ),
        ),
        Center(
          child: TextButton(
            onPressed: ctrl.cooldown > 0 || ctrl.loading ? null : ctrl.resend,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.kBlue,
              disabledForegroundColor: AppColors.kTextSecondary,
            ),
            child: Text(
              ctrl.cooldown > 0
                  ? 'Podrás pedir otro en ${_minutos(ctrl.cooldown)}'
                  : 'Reenviar código',
            ),
          ),
        ),
        Center(
          child: TextButton.icon(
            onPressed: () => context.go('/register'),
            icon: const Icon(
              Icons.arrow_back,
              size: 15,
              color: AppColors.kTextSecondary,
            ),
            label: const Text(
              'Usar otro correo',
              style: TextStyle(fontSize: 13, color: AppColors.kTextSecondary),
            ),
          ),
        ),
      ],
    );
  }
}

class _Verificado extends StatelessWidget {
  const _Verificado();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.check_circle_outline, size: 56, color: AppColors.kBlue),
        const SizedBox(height: 16),
        const Text(
          'Correo verificado',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.kTextPrimary,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Tu cuenta está activa.',
          style: TextStyle(fontSize: 14, color: AppColors.kTextSecondary),
        ),
        const SizedBox(height: 28),
        BotonAuth(
          label: 'Continuar',
          loading: false,
          onPressed: () => context.go(AuthRedirect.consume() ?? '/'),
        ),
      ],
    );
  }
}
