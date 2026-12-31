import 'package:flutter/material.dart' hide MenuTheme;
import 'package:provider/provider.dart';

import '../../../../components/ui/auth_required_modal.dart';
import '../../../../context/auth_context.dart';
import '../../../../context/likes_context.dart';
import '../models/public_menu_model.dart';

// Equivalente a src/modules/menu/public/components/BotonEncanta.jsx en React

/// El "me encanta" del menú, en la portada. [onTotal] recibe el total que devuelve el servidor.
class BotonEncanta extends StatefulWidget {
  const BotonEncanta({
    super.key,
    required this.menuSlug,
    required this.menuCodigo,
    required this.theme,
    required this.total,
    required this.onTotal,
  });

  final String menuSlug;
  final String menuCodigo;
  final MenuTheme theme;
  final int total;
  final ValueChanged<int> onTotal;

  @override
  State<BotonEncanta> createState() => _BotonEncantaState();
}

class _BotonEncantaState extends State<BotonEncanta> {
  bool _enviando = false;

  Future<void> _alternar() async {
    if (!context.read<AuthContext>().isLoggedIn) {
      await showAuthRequiredDialog(context, returnTo: '/menu/${widget.menuSlug}');
      return;
    }
    setState(() => _enviando = true);
    final data = await context.read<LikesContext>().toggleMenu(widget.menuSlug, widget.menuCodigo);
    if (!mounted) return;
    setState(() => _enviando = false);
    if (data?['total'] case final num total) {
      widget.onTotal(total.toInt());
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('No se pudo guardar. Intenta de nuevo.'),
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final encanta = context.watch<LikesContext>().menuLiked(widget.menuCodigo);
    final t = widget.theme;
    final etiqueta = widget.total > 0 ? 'Me encanta (${widget.total})' : 'Me encanta';
    return Semantics(
      button: true,
      selected: encanta,
      label: etiqueta,
      excludeSemantics: true,
      onTap: _enviando ? null : _alternar,
      child: Tooltip(
        message: 'Me encanta',
        excludeFromSemantics: true,
        child: OutlinedButton(
          onPressed: _enviando ? null : _alternar,
          style: OutlinedButton.styleFrom(
            foregroundColor: t.text,
            backgroundColor: t.surfaceAlt,
            side: BorderSide(color: t.border),
            minimumSize: const Size(44, 40),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            shape: const StadiumBorder(),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [
            Icon(encanta ? Icons.favorite : Icons.favorite_border, size: 18, color: t.primary),
            if (widget.total > 0) Text('${widget.total}'),
          ]),
        ),
      ),
    );
  }
}
