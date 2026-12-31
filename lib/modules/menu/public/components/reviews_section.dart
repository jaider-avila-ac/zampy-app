import 'package:flutter/material.dart' hide MenuTheme;
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../context/auth_context.dart';
import '../../../../context/likes_context.dart';
import '../../../../services/auth_redirect.dart';
import '../../../../services/interaccion_service.dart';
import '../../../../shared/borrador.dart';
import '../../../../shared/confirmar_dialog.dart';
import '../../../orders/hooks/pagina_cursor.dart' show mensaje;
import '../models/public_menu_model.dart';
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

// ── Datos demo — mismos que React ────────────────────────────────────────────
const _demoReviews = [
  ReviewModel(
    id: 'd1',
    autorNombre: 'Valentina R.',
    texto: 'Increíble sabor, el servicio es muy rápido. ¡Volveré pronto!',
  ),
  ReviewModel(
    id: 'd2',
    autorNombre: 'Andrés M.',
    texto:
        'La hamburguesa clásica es espectacular. Las papas podrían estar más crujientes.',
  ),
  ReviewModel(
    id: 'd3',
    autorNombre: 'Catalina P.',
    texto: 'El mejor lugar del sector. El combo familiar alcanzó para todos.',
  ),
];

class ReviewsSection extends StatefulWidget {
  const ReviewsSection({
    super.key,
    required this.theme,
    this.menuSlug,
    this.menuCodigo,
    this.meEncantas = 0,
    this.esPropio = false,
    this.staffMode = false,
  });

  final MenuTheme theme;
  final String? menuSlug;
  final String? menuCodigo;
  final int meEncantas;
  final bool esPropio;
  final bool staffMode;

  @override
  State<ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends State<ReviewsSection> with ConBorrador {
  List<ReviewModel> _reviews = [];
  int _encantaTotal = 0;
  bool _meEncanta = false;
  bool _myReview = false;
  bool _loadingEncanta = false;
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
    _encantaTotal = widget.meEncantas;
    if (_isDemo) {
      _reviews = List.from(_demoReviews);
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
      InteraccionService.getResumen(slug),
      if (isLoggedIn) InteraccionService.estadoEncanta(slug),
    ]);

    final page = futures[0] as ResenasPage;
    final resumen = futures[1] as Map<String, dynamic>?;
    final encanta = futures.length > 2
        ? futures[2] as Map<String, dynamic>?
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
      _encantaTotal =
          (resumen?['meEncantas'] as num?)?.toInt() ?? widget.meEncantas;
      _meEncanta = encanta?['meEncanta'] as bool? ?? false;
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

  Future<void> _handleEncanta() async {
    final auth = context.read<AuthContext>();
    if (!auth.isLoggedIn) {
      _showAuthModal();
      return;
    }
    if (_isDemo || widget.menuSlug == null) return;

    final codigo = widget.menuCodigo;
    if (codigo == null || codigo.isEmpty) return;

    setState(() => _loadingEncanta = true);
    try {
      final data = await context.read<LikesContext>().toggleMenu(
        widget.menuSlug!,
        codigo,
      );
      if (data != null && mounted) {
        setState(() {
          _encantaTotal = (data['total'] as num?)?.toInt() ?? _encantaTotal;
        });
      }
    } finally {
      if (mounted) setState(() => _loadingEncanta = false);
    }
  }

  Future<void> _handleSendReview() async {
    final auth = context.read<AuthContext>();
    if (!auth.isLoggedIn) {
      _showAuthModal();
      return;
    }
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    final error = _validateReview(text);
    if (error != null) {
      _showSnack(error, isError: true);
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
        _showSnack('¡Gracias por tu opinión!');
      }
    } catch (e) {
      if (mounted) {
        _showSnack(e.toString().replaceFirst('Exception: ', ''), isError: true);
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
        });
      }
    } finally {
      if (mounted) setState(() => _deletingReview = false);
    }
  }

  /// [resena] null: se reporta el menú.
  Future<void> _reportar([ReviewModel? resena]) async {
    if (!context.read<AuthContext>().isLoggedIn) {
      _showAuthModal();
      return;
    }
    final enviado = await abrirHojaMenu<bool>(
      context,
      HojaReporte(theme: widget.theme, menuSlug: widget.menuSlug!, resena: resena?.id),
    );
    if (enviado == true) _showSnack('Reporte enviado. Verás el resultado en Ajustes, Mis reportes.');
  }

  Future<void> _bloquear(ReviewModel resena) async {
    if (!context.read<AuthContext>().isLoggedIn) {
      _showAuthModal();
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
      _showSnack(mensaje(e, 'No se pudo. Intenta de nuevo.'), isError: true);
    }
  }

  void _showAuthModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: widget.theme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: widget.theme.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Icon(Icons.lock_outline, size: 36, color: widget.theme.primary),
            const SizedBox(height: 12),
            Text(
              'Inicia sesión',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: widget.theme.text,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Necesitas una cuenta para realizar esta acción.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: widget.theme.textMuted),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: widget.theme.primary,
                ),
                onPressed: () {
                  Navigator.of(ctx).pop();
                  if (widget.menuSlug != null) {
                    AuthRedirect.remember('/menu/${widget.menuSlug}');
                  }
                  context.push('/login');
                },
                child: const Text('Iniciar sesión'),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                if (widget.menuSlug != null) {
                  AuthRedirect.remember('/menu/${widget.menuSlug}');
                }
                context.push('/register');
              },
              child: const Text('Crear cuenta'),
            ),
          ],
        ),
      ),
    );
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError
            ? const Color(0xFFef4444)
            : const Color(0xFF4F46E5), // índigo (como los toasts de éxito en React), no verde
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    final auth = context.watch<AuthContext>();
    final likes = context.watch<LikesContext>();
    final isLoggedIn = auth.isLoggedIn;
    final isOwner = widget.esPropio;
    final reviews = _isDemo ? _demoReviews : _reviews;
    final meEncantaActivo = _isDemo
        ? _meEncanta
        : (widget.menuCodigo != null && likes.menuLiked(widget.menuCodigo!));
    final puedeInteractuar = !widget.staffMode && !_isDemo;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header: ícono + "RESEÑAS" + badge + "Me encanta" ──────────
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Icon(Icons.chat_bubble_outline, size: 16, color: t.primary),
                const SizedBox(width: 6),
                Text(
                  'RESEÑAS',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                    color: t.text,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: t.surfaceAlt,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    '${reviews.length}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: t.textMuted,
                    ),
                  ),
                ),
                const Spacer(),
                if (puedeInteractuar)
                  GestureDetector(
                    onTap: _loadingEncanta ? null : _handleEncanta,
                    child: AnimatedOpacity(
                      opacity: _loadingEncanta ? 0.5 : 1,
                      duration: const Duration(milliseconds: 150),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: meEncantaActivo
                              ? const Color(0xFFec4899)
                              : t.surfaceAlt,
                          borderRadius: BorderRadius.circular(t.buttonRadius),
                          border: Border.all(
                            color: meEncantaActivo
                                ? const Color(0xFFec4899)
                                : t.border,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              meEncantaActivo
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              size: 13,
                              color: meEncantaActivo
                                  ? Colors.white
                                  : t.textMuted,
                            ),
                            if (_encantaTotal > 0) ...[
                              const SizedBox(width: 4),
                              Text(
                                '$_encantaTotal',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: meEncantaActivo
                                      ? Colors.white
                                      : t.textMuted,
                                ),
                              ),
                            ],
                            const SizedBox(width: 4),
                            Text(
                              'Me encanta',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: meEncantaActivo
                                    ? Colors.white
                                    : t.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Divider(color: t.border, height: 1),
          const SizedBox(height: 12),

          // ── Formulario o prompt de login ───────────────────────────────
          if (puedeInteractuar && !isOwner) ...[
            if (!isLoggedIn)
              GestureDetector(
                onTap: _showAuthModal,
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
