import 'package:flutter/material.dart' hide MenuTheme;
import 'package:provider/provider.dart';

import '../../../../components/ui/auth_required_modal.dart';
import '../../../../context/auth_context.dart';
import '../../../../services/interaccion_service.dart';
import '../../../../shared/borrador.dart';
import '../../../../shared/confirmar_dialog.dart';
import '../../../orders/hooks/pagina_cursor.dart' show mensaje;
import '../models/public_menu_model.dart';
import '../models/resenas_demo.dart';
import '../models/review_model.dart';
import 'hoja_menu.dart';
import 'hoja_reporte.dart';
import 'resena_card.dart';

// Equivalente a src/modules/menu/public/components/ReviewsSection.jsx en React

String? _validateReview(String texto) {
  if (RegExp(
    r'[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}',
  ).hasMatch(texto)) {
    return 'La reseña no puede contener correos electrónicos';
  }
  if (RegExp(r'https?://|www\.', caseSensitive: false).hasMatch(texto)) {
    return 'La reseña no puede contener enlaces';
  }
  if (RegExp(r'\b\d{7,}\b').hasMatch(texto)) {
    return 'La reseña no puede contener números de teléfono';
  }
  return null;
}

/// La lista de reseñas y el formulario. [onCambio] recibe 1 o -1 cuando la persona deja o borra la suya.
class ReviewsSection extends StatefulWidget {
  const ReviewsSection({
    super.key,
    required this.theme,
    this.menuSlug,
    this.esPropio = false,
    this.staffMode = false,
    this.onCambio,
  });

  final MenuTheme theme;
  final String? menuSlug;
  final bool esPropio;
  final bool staffMode;
  final ValueChanged<int>? onCambio;

  @override
  State<ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends State<ReviewsSection> with ConBorrador {
  List<ReviewModel> _reviews = [];
  bool _myReview = false;
  ({String texto, bool esError})? _aviso;
  bool _confirmDelete = false;
  bool _deletingReview = false;
  bool _sending = false;
  bool _loadingData = true;
  bool _loadingMore = false;
  String? _siguiente;
  final _ctrl = TextEditingController();

  bool get _isDemo => widget.menuSlug == null;

  @override
  String? get claveBorrador => _isDemo ? null : 'resena-${widget.menuSlug}';
  @override
  Map<String, TextEditingController> get textosBorrador => {'texto': _ctrl};

  @override
  void initState() {
    super.initState();
    if (_isDemo) {
      _reviews = resenasDemo;
      _loadingData = false;
    } else {
      _loadData();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final slug = widget.menuSlug!;
    final isLoggedIn = context.read<AuthContext>().isLoggedIn;

    final futures = await Future.wait([
      isLoggedIn
          ? InteraccionService.misResenas(slug)
          : InteraccionService.getResenas(slug),
      if (isLoggedIn) InteraccionService.estadoEncanta(slug),
    ]);

    final page = futures[0] as ResenasPage;
    final encanta = futures.length > 1
        ? futures[1] as Map<String, dynamic>?
        : null;

    if (!mounted) return;
    setState(() {
      _reviews = page.items
          .whereType<Map<String, dynamic>>()
          .map(ReviewModel.fromJson)
          .toList();
      _siguiente = page.siguiente;
      // la lista llega por páginas: si ya escribió una lo dice el backend
      _myReview = encanta?['tengoResena'] as bool? ?? _reviews.any((r) => r.esPropia);
      _loadingData = false;
    });
  }

  Future<void> _loadMoreReviews() async {
    if (_siguiente == null || _loadingMore) return;
    final auth = context.read<AuthContext>();
    setState(() => _loadingMore = true);
    try {
      final page = auth.isLoggedIn
          ? await InteraccionService.misResenas(
              widget.menuSlug!,
              despues: _siguiente,
            )
          : await InteraccionService.getResenas(
              widget.menuSlug!,
              despues: _siguiente,
            );
      if (!mounted) return;
      setState(() {
        _reviews = [
          ..._reviews,
          ...page.items.whereType<Map<String, dynamic>>().map(
            ReviewModel.fromJson,
          ),
        ];
        _siguiente = page.siguiente;
      });
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _handleSendReview() async {
    final auth = context.read<AuthContext>();
    if (!auth.isLoggedIn) {
      _pedirSesion();
      return;
    }
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    final error = _validateReview(text);
    if (error != null) {
      _avisar(error, esError: true);
      return;
    }
    setState(() => _sending = true);
    try {
      final data = await InteraccionService.crearResena(widget.menuSlug!, text);
      if (data != null && mounted) {
        final newReview = ReviewModel.fromJson(data);
        setState(() {
          _reviews = [newReview, ..._reviews];
          _myReview = true;
          _ctrl.clear();
        });
        borradorGuardado();
        widget.onCambio?.call(1);
        _avisar('¡Gracias por tu opinión!');
      }
    } catch (e) {
      if (mounted) {
        _avisar(e.toString().replaceFirst('Exception: ', ''), esError: true);
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _handleDeleteReview() async {
    setState(() => _deletingReview = true);
    try {
      await InteraccionService.eliminarResena(widget.menuSlug!);
      if (mounted) {
        setState(() {
          _reviews = _reviews.where((r) => !r.esPropia).toList();
          _myReview = false;
          _confirmDelete = false;
          _aviso = null;
        });
        widget.onCambio?.call(-1);
      }
    } catch (e) {
      _avisar(mensaje(e, 'No se pudo borrar. Intenta de nuevo.'), esError: true);
    } finally {
      if (mounted) setState(() => _deletingReview = false);
    }
  }

  /// [resena] null: se reporta el menú.
  Future<void> _reportar([ReviewModel? resena]) async {
    if (!context.read<AuthContext>().isLoggedIn) {
      _pedirSesion();
      return;
    }
    final enviado = await abrirHojaMenu<bool>(
      context,
      HojaReporte(theme: widget.theme, menuSlug: widget.menuSlug!, resena: resena?.id),
    );
    if (enviado == true) _avisar('Reporte enviado. Verás el resultado en Ajustes, Mis reportes.');
  }

  Future<void> _bloquear(ReviewModel resena) async {
    if (!context.read<AuthContext>().isLoggedIn) {
      _pedirSesion();
      return;
    }
    final aviso = Confirmacion(
      '¿Bloquear a ${resena.autorNombre}?',
      'No verás sus reseñas en ningún menú. No le avisamos, y puedes desbloquearla cuando quieras.',
      'Bloquear',
      peligro: true,
    );
    if (!await confirmar(context, aviso)) return;
    await _cambiarBloqueo(() => InteraccionService.bloquearAutor(widget.menuSlug!, resena.id));
  }

  Future<void> _desbloquear(ReviewModel resena) =>
      _cambiarBloqueo(() => InteraccionService.desbloquearAutor(widget.menuSlug!, resena.id));

  Future<void> _cambiarBloqueo(Future<void> Function() cambio) async {
    try {
      await cambio();
      if (mounted) await _loadData();
    } catch (e) {
      _avisar(mensaje(e, 'No se pudo. Intenta de nuevo.'), esError: true);
    }
  }

  Future<void> _pedirSesion() => showAuthRequiredDialog(
        context,
        returnTo: '/menu/${widget.menuSlug}?resenas=1',
        message: 'Necesitas una cuenta para esto.',
      );

  // dentro de la hoja: un SnackBar quedaría tapado por ella
  void _avisar(String texto, {bool esError = false}) {
    if (mounted) setState(() => _aviso = (texto: texto, esError: esError));
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    final auth = context.watch<AuthContext>();
    final isLoggedIn = auth.isLoggedIn;
    final isOwner = widget.esPropio;
    final reviews = _reviews;
    final puedeInteractuar = !widget.staffMode && !_isDemo;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_aviso case final aviso?)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  aviso.texto,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: aviso.esError ? const Color(0xFFef4444) : t.text,
                  ),
                ),
              ),
            ),

          // ── Formulario o prompt de login ───────────────────────────────
          if (puedeInteractuar && !isOwner) ...[
            if (!isLoggedIn)
              GestureDetector(
                onTap: _pedirSesion,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: t.surfaceAlt,
                    borderRadius: BorderRadius.circular(t.cardRadius),
                    border: Border.all(color: t.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: t.primary.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.chat_bubble_outline,
                          size: 15,
                          color: t.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '¿Quieres dejar tu reseña?',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: t.text,
                            ),
                          ),
                          Text(
                            'Inicia sesión o regístrate →',
                            style: TextStyle(fontSize: 11, color: t.primary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )
            else if (_myReview)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: t.surfaceAlt,
                  borderRadius: BorderRadius.circular(t.cardRadius),
                  border: Border.all(color: t.border),
                ),
                child: _confirmDelete
                    ? Row(
                        children: [
                          Text(
                            '¿Eliminar tu reseña?',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFef4444),
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: _deletingReview
                                ? null
                                : () => setState(() => _confirmDelete = false),
                            child: Text(
                              'Cancelar',
                              style: TextStyle(fontSize: 11, color: t.text),
                            ),
                          ),
                          const SizedBox(width: 4),
                          ElevatedButton(
                            onPressed: _deletingReview
                                ? null
                                : _handleDeleteReview,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFef4444),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              textStyle: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              _deletingReview ? 'Eliminando…' : 'Sí, eliminar',
                            ),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Text(
                            'Ya dejaste una reseña en este menú',
                            style: TextStyle(fontSize: 12, color: t.textMuted),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () => setState(() => _confirmDelete = true),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.delete_outline,
                                  size: 13,
                                  color: Color(0xFFef4444),
                                ),
                                const SizedBox(width: 3),
                                const Text(
                                  'Eliminar',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFFef4444),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
              )
            else ...[
              // Textarea + botón enviar
              _ReviewForm(
                theme: t,
                ctrl: _ctrl,
                sending: _sending,
                onSend: _handleSendReview,
              ),
              const SizedBox(height: 12),
            ],
          ],

          // ── Lista de reseñas o estado vacío ────────────────────────────
          if (_loadingData)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: CircularProgressIndicator(color: t.primary),
              ),
            )
          else if (reviews.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  children: [
                    Icon(
                      Icons.chat_bubble_outline,
                      size: 36,
                      color: t.textMuted.withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Sé el primero en dejar una reseña',
                      style: TextStyle(fontSize: 13, color: t.textMuted),
                    ),
                  ],
                ),
              ),
            )
          else
            Column(
              children: reviews
                  .map(
                    (rev) => ResenaCard(
                      review: rev,
                      theme: t,
                      onReportar: _isDemo || rev.esPropia ? null : () => _reportar(rev),
                      onBloquear: () => _bloquear(rev),
                      onDesbloquear: () => _desbloquear(rev),
                    ),
                  )
                  .toList(),
            ),
          if (!_isDemo && _siguiente != null)
            Center(
              child: TextButton(
                onPressed: _loadingMore ? null : _loadMoreReviews,
                child: Text(
                  _loadingMore ? 'Cargando…' : 'Ver más reseñas',
                  style: TextStyle(
                    color: t.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          if (puedeInteractuar && !isOwner)
            Center(
              child: TextButton.icon(
                onPressed: _reportar,
                icon: Icon(Icons.flag_outlined, size: 15, color: t.textMuted),
                label: Text(
                  'Reportar este menú',
                  style: TextStyle(
                    fontSize: 12,
                    color: t.textMuted,
                    decoration: TextDecoration.underline,
                    decorationColor: t.textMuted,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Widget del formulario de reseña ──────────────────────────────────────────
class _ReviewForm extends StatefulWidget {
  const _ReviewForm({
    required this.theme,
    required this.ctrl,
    required this.sending,
    required this.onSend,
  });
  final MenuTheme theme;
  final TextEditingController ctrl;
  final bool sending;
  final VoidCallback onSend;

  @override
  State<_ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends State<_ReviewForm> {
  @override
  void initState() {
    super.initState();
    widget.ctrl.addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    final text = widget.ctrl.text;
    final error = text.trim().isNotEmpty ? _validateReview(text.trim()) : null;
    final tooLong = text.length > 150;
    final canSend =
        text.trim().isNotEmpty && !tooLong && error == null && !widget.sending;
    final borderCol = (tooLong || (error != null && text.trim().isNotEmpty))
        ? const Color(0xFFef4444)
        : t.border;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: BorderRadius.circular(t.cardRadius),
                  border: Border.all(color: borderCol),
                ),
                child: TextField(
                  controller: widget.ctrl,
                  maxLines: 2,
                  minLines: 2,
                  maxLength: 150,
                  buildCounter:
                      (
                        _, {
                        required currentLength,
                        required isFocused,
                        maxLength,
                      }) => null,
                  style: TextStyle(fontSize: 13, color: t.text),
                  decoration: InputDecoration(
                    hintText: 'Comparte tu experiencia...',
                    hintStyle: TextStyle(fontSize: 13, color: t.textMuted),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: canSend ? widget.onSend : null,
              child: AnimatedOpacity(
                opacity: canSend ? 1.0 : 0.4,
                duration: const Duration(milliseconds: 150),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: t.primary,
                    borderRadius: BorderRadius.circular(t.buttonRadius),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.send_outlined,
                        size: 13,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        widget.sending ? 'Enviando…' : 'Enviar',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        if (error != null && text.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              error,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Color(0xFFef4444),
              ),
            ),
          ),
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '${150 - text.length} caracteres restantes',
              style: TextStyle(
                fontSize: 11,
                color: tooLong ? const Color(0xFFef4444) : t.textMuted,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
