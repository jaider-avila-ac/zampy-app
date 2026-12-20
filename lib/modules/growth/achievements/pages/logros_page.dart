import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../hooks/use_logros.dart';
import '../components/logro_card.dart';
import '../../../../shared/app_colors.dart';
import '../../../../shared/app_header.dart';
import '../../../../components/layout/sidebar.dart';
import '../../../../shared/responsive.dart';
import '../../../../services/mis_menus_service.dart';
import '../../../dashboard/models/dashboard_models.dart';

// Equivalente a src/modules/growth/achievements/pages/LogrosPage.jsx (/menus/:codigo/logros).
// Los logros son de este menú: su progreso y sus días, que solo el dueño aplica a este mismo menú.

class LogrosPage extends StatefulWidget {
  const LogrosPage({super.key, required this.codigo});

  /// Código del menú.
  final String codigo;

  @override
  State<LogrosPage> createState() => _LogrosPageState();
}

class _LogrosPageState extends State<LogrosPage> {
  MenuResumen? _menu;

  @override
  void initState() {
    super.initState();
    // nombre del menú y si quien mira es el dueño (solo el dueño aplica los días)
    MisMenusService.getResumen(widget.codigo).then((m) {
      if (mounted) setState(() => _menu = m);
    }).catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => UseLogros(widget.codigo)..load(),
      child: _LogrosView(codigo: widget.codigo, menu: _menu),
    );
  }
}

class _LogrosView extends StatelessWidget {
  const _LogrosView({required this.codigo, required this.menu});
  final String codigo;
  final MenuResumen? menu;

  void _goBack(BuildContext context) {
    if (GoRouter.of(context).canPop()) {
      GoRouter.of(context).pop();
    } else {
      context.go('/menus/$codigo');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<UseLogros>();
    final esDueno = menu?.esPropio == true;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (_, _) => _goBack(context),
      child: Scaffold(
        backgroundColor: AppColors.kBgPage,
        drawer: const AppSidebar(),
        appBar: AppHeader(
          title: menu != null && menu!.nombre.isNotEmpty ? 'Logros · ${menu!.nombre}' : 'Logros',
          actions: [
            if (ctrl.desbloqueados.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color:        AppColors.kSkeleton,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${ctrl.desbloqueados.length} '
                      'desbloqueado${ctrl.desbloqueados.length != 1 ? 's' : ''}',
                      style: const TextStyle(
                        fontSize:   11,
                        fontWeight: FontWeight.w600,
                        color:      AppColors.kTextSecondary,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        // Recarga deslizando desde arriba (pull-to-refresh)
        body: RefreshIndicator(
          color: AppColors.kBlue,
          onRefresh: ctrl.load,
          child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Banner informativo
            SliverPadding(
              padding: contenidoPadding(context, horizontal: 20, top: 16, bottom: 0),
              sliver: const SliverToBoxAdapter(child: _InfoBanner()),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // Mensajes y aplicar días a un menú
            SliverPadding(
              padding: contenidoPadding(context, horizontal: 20, top: 0, bottom: 0),
              sliver: SliverToBoxAdapter(child: _Avisos(ctrl: ctrl, esDueno: esDueno)),
            ),

            // Cargando
            if (ctrl.loading && ctrl.logros.isEmpty)
              const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.kBlue),
                ),
              )

            // Error sin datos: se muestra en _Avisos con reintento
            else if (ctrl.error)
              const SliverToBoxAdapter(child: SizedBox.shrink())

            // Sin logros
            else if (ctrl.logros.isEmpty)
              const SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'No hay logros configurados',
                        style: TextStyle(
                          fontSize:   15,
                          fontWeight: FontWeight.w700,
                          color:      AppColors.kTextPrimary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text('Vuelve pronto.',
                          style: TextStyle(fontSize: 13, color: AppColors.kTextMuted)),
                    ],
                  ),
                ),
              )

            // Listas
            else
              SliverPadding(
                padding: contenidoPadding(context, horizontal: 20, top: 0, bottom: 32),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    if (ctrl.pendientes.isNotEmpty) ...[
                      const _SectionLabel('Por desbloquear'),
                      const SizedBox(height: 8),
                      ...ctrl.pendientes.map((l) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: LogroCard(logro: l),
                          )),
                      const SizedBox(height: 16),
                    ],
                    if (ctrl.desbloqueados.isNotEmpty) ...[
                      const _SectionLabel('Desbloqueados'),
                      const SizedBox(height: 8),
                      ...ctrl.desbloqueados.map((l) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: LogroCard(
                              logro: l,
                              selectable: esDueno && l.disponible,
                              selected: ctrl.selected.contains(l.codigo),
                              onSelect: () => ctrl.toggleSelected(l.codigo),
                            ),
                          )),
                    ],
                  ]),
                ),
              ),
          ],
        ),
        ),
      ),
    );
  }
}

// ── Avisos y aplicar recompensas ──────────────────────────────────────────────

class _Avisos extends StatelessWidget {
  const _Avisos({required this.ctrl, required this.esDueno});
  final UseLogros ctrl;
  final bool esDueno;

  @override
  Widget build(BuildContext context) {
    final n = ctrl.selected.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (ctrl.error)
          _Mensaje(
            color: const Color(0xFFB91C1C),
            bg: const Color(0xFFFEF2F2),
            border: const Color(0xFFFECACA),
            texto: 'No se pudieron cargar los logros.',
            accion: 'Reintentar',
            onAccion: ctrl.refetch,
          ),
        if (ctrl.actionError.isNotEmpty)
          _Mensaje(
            color: const Color(0xFFB91C1C),
            bg: const Color(0xFFFEF2F2),
            border: const Color(0xFFFECACA),
            texto: ctrl.actionError,
          ),
        if (ctrl.success.isNotEmpty)
          _Mensaje(
            color: const Color(0xFF4338CA),
            bg: const Color(0xFFEEF2FF),
            border: const Color(0xFFC7D2FE),
            texto: ctrl.success,
          ),
        if (ctrl.disponibles.isNotEmpty && !esDueno)
          const _Mensaje(
            color: AppColors.kTextSecondary,
            bg: Color(0xFFF8FAFC),
            border: Color(0xFFE2E8F0),
            texto: 'Este menú tiene días por aplicar. Solo el dueño del menú puede aplicarlos.',
          ),
        if (ctrl.disponibles.isNotEmpty && esDueno)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF2FF),
              border: Border.all(color: const Color(0xFFC7D2FE)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Aplicar días a este menú',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1E1B4B))),
                          SizedBox(height: 2),
                          Text('Selecciona las recompensas que quieres usar. Después no se pueden deshacer.',
                              style: TextStyle(fontSize: 12, color: Color(0xFF4338CA))),
                        ],
                      ),
                    ),
                    if (ctrl.selected.length < ctrl.disponibles.length)
                      TextButton(
                        onPressed: ctrl.applying ? null : ctrl.seleccionarTodo,
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF4338CA),
                          minimumSize: const Size(0, 28),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        child: const Text('Elegir todas',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
                                decoration: TextDecoration.underline)),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: ctrl.puedeAplicar ? ctrl.aplicar : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.kBlue,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(ctrl.applying
                      ? 'Aplicando…'
                      : n == 0
                          ? 'Marca las recompensas que quieres aplicar'
                          : 'Aplicar $n recompensa${n == 1 ? '' : 's'}'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Mensaje extends StatelessWidget {
  const _Mensaje({
    required this.color,
    required this.bg,
    required this.border,
    required this.texto,
    this.accion,
    this.onAccion,
  });
  final Color color;
  final Color bg;
  final Color border;
  final String texto;
  final String? accion;
  final VoidCallback? onAccion;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(color: border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(child: Text(texto, style: TextStyle(fontSize: 12, color: color))),
            if (accion != null)
              TextButton(
                onPressed: onAccion,
                style: TextButton.styleFrom(
                  foregroundColor: color,
                  minimumSize: const Size(0, 28),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: Text(accion!,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
                        decoration: TextDecoration.underline)),
              ),
          ],
        ),
      );
}

// ── Widgets auxiliares ────────────────────────────────────────────────────────

class _InfoBanner extends StatelessWidget {
  const _InfoBanner();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color:        const Color(0xFFEEF2FF),
          border:       Border.all(color: const Color(0xFFE0E7FF)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          'El progreso es solo de este menú: sus visitas, sus "me encanta", sus reseñas y las '
          'invitaciones hechas con su enlace. Los días que gane se aplican a este mismo menú.',
          style: TextStyle(fontSize: 12, color: Color(0xFF4338CA), height: 1.5),
        ),
      );
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize:      10,
          fontWeight:    FontWeight.w600,
          letterSpacing: 0.8,
          color:         AppColors.kTextMuted,
        ),
      );
}
