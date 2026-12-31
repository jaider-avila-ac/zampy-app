import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../components/ui/imagen_red.dart';
import '../../../context/auth_context.dart';
import '../../../shared/app_colors.dart';
import '../../../shared/app_header.dart';
import '../../../shared/borrador.dart';
import '../../../shared/location_cascade_input.dart';
import '../../../shared/telefono_input.dart';
import '../../../components/layout/sidebar.dart';
import '../hooks/use_profile.dart';
import '../../../shared/responsive.dart';

// Equivalente a src/modules/profile/pages/ProfilePage.jsx en React

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthContext>();
    return ChangeNotifierProvider(
      create: (_) => UseProfile(
        auth: auth,
        alRecuperar: (descartar) {
          if (context.mounted) avisarBorrador(context, descartar);
        },
      ),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<UseProfile>();

    return Scaffold(
      backgroundColor: AppColors.kBgPage,
      drawer: const AppSidebar(),
      appBar: const AppHeader(title: 'Mi perfil'),
      body: ListView(
        padding: contenidoPadding(context, top: 20, bottom: 40),
        children: [

          // ── Datos personales ─────────────────────────────────────────────
          _PersonalDataCard(ctrl: ctrl),
          const SizedBox(height: 20),

          // ── Ubicación (municipio del catálogo) ───────────────────────────
          _UbicacionCard(ctrl: ctrl),
          const SizedBox(height: 20),

          // ── Datos para pedidos ───────────────────────────────────────────
          _ContactoCard(ctrl: ctrl),

          // ── Cambiar contraseña (solo LOCAL) ──────────────────────────────
          if (ctrl.isLocal) ...[
            const SizedBox(height: 20),
            _PasswordCard(ctrl: ctrl),
          ],
        ],
      ),
    );
  }
}

// ── Tarjeta de datos personales ───────────────────────────────────────────────

class _PersonalDataCard extends StatelessWidget {
  const _PersonalDataCard({required this.ctrl});
  final UseProfile ctrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(20),
        border:       Border.all(color: AppColors.kCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ── Avatar ─────────────────────────────────────────────────────
          _AvatarSection(ctrl: ctrl),
          const SizedBox(height: 20),

          // ── Nombre ─────────────────────────────────────────────────────
          _LabeledField(
            key: ValueKey('nombre-${ctrl.datosVersion}'),
            label:    'Nombre',
            value:    ctrl.nombre,
            onChanged: ctrl.setNombre,
          ),
          const SizedBox(height: 12),

          // ── Apellido ───────────────────────────────────────────────────
          _LabeledField(
            key: ValueKey('apellido-${ctrl.datosVersion}'),
            label:    'Apellido',
            value:    ctrl.apellido,
            onChanged: ctrl.setApellido,
          ),
          const SizedBox(height: 12),

          // ── Email (read-only) ──────────────────────────────────────────
          _EmailField(
            email:    context.read<AuthContext>().email ?? '',
            provider: ctrl.provider,
          ),

          // ── Error ──────────────────────────────────────────────────────
          if (ctrl.errorPerfil.isNotEmpty) ...[
            const SizedBox(height: 12),
            _ErrorBox(message: ctrl.errorPerfil),
          ],
          const SizedBox(height: 16),

          // ── Botón guardar ──────────────────────────────────────────────
          _SaveButton(
            saving:  ctrl.saving,
            saved:   ctrl.saved,
            label:   ctrl.saved ? 'Guardado' : ctrl.saving ? 'Guardando...' : 'Guardar cambios',
            onTap:   ctrl.handleSavePerfil,
            color:   AppColors.kBlue,
          ),
        ],
      ),
    );
  }
}

class _AvatarSection extends StatelessWidget {
  const _AvatarSection({required this.ctrl});
  final UseProfile ctrl;

  @override
  Widget build(BuildContext context) {
    final avatarSrc = ctrl.avatarSrc;
    final isLocal   = ctrl.preview != null;

    return Row(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            // Círculo con imagen o inicial
            SizedBox(
              width: 80, height: 80,
              child: ClipOval(
                child: avatarSrc != null
                    ? (isLocal
                        ? Image.file(File(avatarSrc), cacheWidth: 320, fit: BoxFit.cover)
                        : ImagenRed(avatarSrc, ancho: 80, respaldo: _InitialCircle(
                              initial: ctrl.initial)))
                    : _InitialCircle(initial: ctrl.initial),
              ),
            ),
            // Botón cámara
            Positioned(
              bottom: 0, right: 0,
              child: GestureDetector(
                onTap: ctrl.pickImage,
                child: Container(
                  width: 28, height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color:        AppColors.kBlue,
                    shape:        BoxShape.circle,
                    boxShadow: [BoxShadow(
                      color:     Colors.black.withValues(alpha: 0.2),
                      blurRadius: 4, offset: const Offset(0, 2),
                    )],
                  ),
                  child: const Icon(Icons.photo_camera, size: 13, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.read<AuthContext>().displayName,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
                    color: AppColors.kTextPrimary),
              ),
              Text(
                context.read<AuthContext>().email ?? '',
                style: const TextStyle(fontSize: 12, color: AppColors.kTextMuted),
              ),
              const SizedBox(height: 4),
              const Text(
                'Toca el ícono de cámara para cambiar tu foto',
                style: TextStyle(fontSize: 10, color: AppColors.kTextMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InitialCircle extends StatelessWidget {
  const _InitialCircle({required this.initial});
  final String initial;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80, height: 80,
      color: AppColors.kBlue,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900,
            color: Colors.white),
      ),
    );
  }
}

// ── Tarjeta de contraseña ─────────────────────────────────────────────────────

class _PasswordCard extends StatelessWidget {
  const _PasswordCard({required this.ctrl});
  final UseProfile ctrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(20),
        border:       Border.all(color: AppColors.kCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título
          const Row(
            children: [
              Icon(Icons.key_outlined, size: 15, color: AppColors.kBlue),
              SizedBox(width: 6),
              Text('Cambiar contraseña',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
                      color: AppColors.kTextPrimary)),
            ],
          ),
          const SizedBox(height: 2),
          const Text('Elige una contraseña segura de al menos 6 caracteres',
              style: TextStyle(fontSize: 11, color: AppColors.kTextMuted)),
          const SizedBox(height: 16),

          // Contraseña actual
          _PasswordField(
            key:         ValueKey('pwd-actual-${ctrl.pwdVersion}'),
            label:       'Contraseña actual',
            value:       ctrl.currentPwd,
            show:        ctrl.showCurrent,
            onChanged:   ctrl.setCurrentPwd,
            onToggle:    ctrl.toggleShowCurrent,
          ),
          const SizedBox(height: 12),

          // Nueva contraseña
          _PasswordField(
            key:       ValueKey('pwd-nueva-${ctrl.pwdVersion}'),
            label:     'Nueva contraseña',
            value:     ctrl.newPwd,
            show:      ctrl.showNew,
            onChanged: ctrl.setNewPwd,
            onToggle:  ctrl.toggleShowNew,
          ),

          // Error
          if (ctrl.errorPwd.isNotEmpty) ...[
            const SizedBox(height: 12),
            _ErrorBox(message: ctrl.errorPwd),
          ],
          const SizedBox(height: 16),

          // Botón
          _SaveButton(
            saving:  ctrl.savingPwd,
            saved:   ctrl.savedPwd,
            label:   ctrl.savedPwd
                ? 'Contraseña actualizada'
                : ctrl.savingPwd ? 'Guardando...' : 'Actualizar contraseña',
            onTap:   ctrl.handleSavePwd,
            color:   AppColors.kBlue,
          ),
        ],
      ),
    );
  }
}

// ── Ubicación ─────────────────────────────────────────────────────────────────

class _UbicacionCard extends StatelessWidget {
  const _UbicacionCard({required this.ctrl});
  final UseProfile ctrl;

  @override
  Widget build(BuildContext context) {
    return _Card(
      icon:     Icons.location_on_outlined,
      title:    'Tu ubicación',
      subtitle: 'Se usa para mostrarte lugares y promociones cerca de ti en Explorar.',
      children: [
        LocationCascadeInput(
          key:              ValueKey('ubicacion-${ctrl.ubicacionVersion}'),
          value:            ctrl.ubicacion,
          onChange:         ctrl.setUbicacion,
          mostrarDireccion: false,
        ),
        if (ctrl.errorUbicacion.isNotEmpty) ...[
          const SizedBox(height: 12),
          _ErrorBox(message: ctrl.errorUbicacion),
        ],
        const SizedBox(height: 16),
        _SaveButton(
          saving: ctrl.savingUbicacion,
          saved:  ctrl.savedUbicacion,
          label:  ctrl.savedUbicacion
              ? 'Ubicación guardada'
              : ctrl.savingUbicacion ? 'Guardando...' : 'Guardar ubicación',
          onTap:  ctrl.ubicacion.hasMunicipio ? ctrl.handleSaveUbicacion : null,
          color:  AppColors.kBlue,
        ),
      ],
    );
  }
}

// ── Información para pedidos ──────────────────────────────────────────────────

class _ContactoCard extends StatelessWidget {
  const _ContactoCard({required this.ctrl});
  final UseProfile ctrl;

  @override
  Widget build(BuildContext context) {
    final v = ctrl.contactoVersion;
    return _Card(
      icon:     Icons.shopping_cart_outlined,
      title:    'Información para pedidos',
      subtitle: 'Opcional — se usa para agilizar tus pedidos por WhatsApp en los '
          'restaurantes que lo tengan habilitado.',
      children: [
        TelefonoInput(
          key:         ValueKey('tel-$v'),
          label:       'Número de WhatsApp',
          value:       ctrl.telefono,
          onChanged:   ctrl.setTelefono,
          paisDefecto: ctrl.ubicacion.paisCodigo ?? 'CO',
        ),
        const SizedBox(height: 12),
        _LabeledField(
          key:       ValueKey('dir-$v'),
          label:     'Dirección de entrega',
          value:     ctrl.direccion,
          onChanged: ctrl.setDireccion,
          hint:      'Ej: Calle 45 #12-30, Apto 201',
          maxLength: 255,
        ),
        const SizedBox(height: 12),
        _LabeledField(
          key:       ValueKey('ref-$v'),
          label:     'Referencia de dirección (opcional)',
          value:     ctrl.direccionReferencia,
          onChanged: ctrl.setDireccionReferencia,
          hint:      'Ej: Al lado de la casa roja, donde reparan carros',
          maxLength: 255,
        ),
        if (ctrl.errorContact.isNotEmpty) ...[
          const SizedBox(height: 12),
          _ErrorBox(message: ctrl.errorContact),
        ],
        const SizedBox(height: 16),
        _SaveButton(
          saving: ctrl.savingContact,
          saved:  ctrl.savedContact,
          label:  ctrl.savedContact
              ? 'Guardado'
              : ctrl.savingContact ? 'Guardando...' : 'Guardar información de contacto',
          onTap:  ctrl.handleSaveContacto,
          color:  AppColors.kBlue,
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.children,
  });
  final IconData     icon;
  final String       title;
  final String       subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(20),
        border:       Border.all(color: AppColors.kCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: AppColors.kBlue),
              const SizedBox(width: 6),
              Expanded(
                child: Text(title,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
                        color: AppColors.kTextPrimary)),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(subtitle,
              style: const TextStyle(fontSize: 11, color: AppColors.kTextMuted)),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

// ── Widgets reutilizables ─────────────────────────────────────────────────────

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.hint,
    this.maxLength,
  });
  final String          label;
  final String          value;
  final ValueChanged<String> onChanged;
  final String?         hint;
  final int?            maxLength;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                color: AppColors.kTextMuted)),
        const SizedBox(height: 4),
        TextFormField(
          initialValue: value,
          onChanged:    onChanged,
          maxLength:    maxLength,
          style: const TextStyle(fontSize: 14, color: AppColors.kTextPrimary),
          decoration: InputDecoration(
            isDense:      true,
            hintText:     hint,
            hintStyle:    const TextStyle(fontSize: 13, color: AppColors.kTextMuted),
            counterText:  '',
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            filled:       true,
            fillColor:    Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.kCardBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.kCardBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.kBlue, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

class _EmailField extends StatelessWidget {
  const _EmailField({required this.email, required this.provider});
  final String  email;
  final String? provider;

  @override
  Widget build(BuildContext context) {
    final hint = provider == 'GOOGLE'
        ? 'Gestionado por Google — no editable'
        : 'El correo no se puede cambiar';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Correo electrónico',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                color: AppColors.kTextMuted)),
        const SizedBox(height: 4),
        TextFormField(
          initialValue: email,
          enabled:      false,
          style: const TextStyle(fontSize: 14, color: AppColors.kTextMuted),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            filled:     true,
            fillColor:  const Color(0xFFF8FAFC),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.kCardBorder),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.kCardBorder),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(hint,
              style: const TextStyle(fontSize: 10, color: AppColors.kTextMuted)),
        ),
      ],
    );
  }
}

class _PasswordField extends StatelessWidget {
  const _PasswordField({
    super.key,
    required this.label,
    required this.value,
    required this.show,
    required this.onChanged,
    required this.onToggle,
  });
  final String          label;
  final String          value;
  final bool            show;
  final ValueChanged<String> onChanged;
  final VoidCallback    onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                color: AppColors.kTextMuted)),
        const SizedBox(height: 4),
        TextFormField(
          obscureText: !show,
          initialValue: value,
          onChanged:   onChanged,
          style: const TextStyle(fontSize: 14, color: AppColors.kTextPrimary),
          decoration: InputDecoration(
            isDense: true,
            hintText: '••••••••',
            hintStyle: const TextStyle(color: AppColors.kTextMuted),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            filled:     true,
            fillColor:  Colors.white,
            suffixIcon: GestureDetector(
              onTap: onToggle,
              child: Icon(
                show ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                size: 18, color: AppColors.kTextMuted,
              ),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.kCardBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.kCardBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.kBlue, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({
    required this.saving,
    required this.saved,
    required this.label,
    required this.onTap,
    required this.color,
  });
  final bool         saving;
  final bool         saved;
  final String       label;
  final VoidCallback? onTap;
  final Color        color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: (saving || saved) ? null : onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: (saving || saved || onTap == null) ? 0.6 : 1.0,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color:        color,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (saved)
                const Icon(Icons.check, size: 15, color: Colors.white)
              else if (saving)
                const SizedBox(
                  width: 15, height: 15,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                ),
              if (saving || saved) const SizedBox(width: 8),
              Text(label,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
                      color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color:        const Color(0xFFFFF1F2),
        borderRadius: BorderRadius.circular(12),
        border:       Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Text(message,
          style: const TextStyle(fontSize: 12, color: Color(0xFFDC2626))),
    );
  }
}
