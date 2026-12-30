import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../components/layout/sidebar.dart';
import '../../../context/notificacion_context.dart';
import '../../../services/suscripcion_service.dart';
import '../../../shared/app_colors.dart';
import '../components/auto_charge_section.dart';
import '../utils/estado_suscripcion.dart';
import '../utils/sus_format.dart';
import '../../../shared/responsive.dart';

// Equivalente a src/modules/subscription/pages/SuscripcionDetailPage.jsx en React
// (+ hooks/useSuscripcionDetail.js: recarga con el aviso en vivo de suscripción, sin sondeo).

const Map<String, (String, Color, Color)> _pagoCfg = {
  'APPROVED': ('Aprobado', Color(0xFF4F46E5), Color(0xFFEEF2FF)),
  'PENDING': ('Pendiente', Color(0xFFB45309), Color(0xFFFFFBEB)),
  'DECLINED': ('Rechazado', Color(0xFF334155), Color(0xFFF1F5F9)),
  'REJECTED': ('Rechazado', Color(0xFF334155), Color(0xFFF1F5F9)),
  'ERROR': ('Error', Color(0xFF334155), Color(0xFFF1F5F9)),
  'FAILED': ('Fallido', Color(0xFF334155), Color(0xFFF1F5F9)),
  'EXPIRED': ('Vencido', Color(0xFF475569), Color(0xFFF1F5F9)),
  'CANCELLED': ('Anulado', Color(0xFF475569), Color(0xFFF1F5F9)),
  'REFUNDED': ('Reembolsado', Color(0xFF475569), Color(0xFFF1F5F9)),
  'VOIDED': ('Anulado', Color(0xFF475569), Color(0xFFF1F5F9)),
};

const Map<String, String> _metodoLabels = {
  'GOOGLE_PLAY': 'Google Play',
  'CARD': 'Tarjeta',
  'PSE': 'PSE',
  'NEQUI': 'Nequi',
  'DAVIPLATA': 'Daviplata',
  'BANCOLOMBIA_TRANSFER': 'Bancolombia',
  'BANCOLOMBIA_COLLECT': 'Bancolombia Collect',
};

class SuscripcionDetailPage extends StatefulWidget {
  const SuscripcionDetailPage({super.key, required this.susId});
  final String susId;

  @override
  State<SuscripcionDetailPage> createState() => _SuscripcionDetailPageState();
}

class _SuscripcionDetailPageState extends State<SuscripcionDetailPage> {
  Map<String, dynamic>? _sus;
  bool _loading = true;
  String _error = '';
  bool _canceling = false;
  bool _expandAutoCharge = false;
  int _ultimoAviso = 0;
  final _autoChargeKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _ultimoAviso = context.read<NotificacionContext>().suscripcionSeq;
    _load().whenComplete(() {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // El estado nuevo (pago aprobado, recordatorios…) llega por el aviso en vivo.
    final seq = Provider.of<NotificacionContext>(context).suscripcionSeq;
    if (seq != _ultimoAviso) {
      _ultimoAviso = seq;
      _load();
    }
  }

  Future<void> _load() async {
    try {
      final data = await SuscripcionService.getMiSuscripcionById(widget.susId);
      if (mounted) {
        setState(() {
          _sus = data;
          _error = '';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  void _irACheckout(String tipo) {
    final menId = _sus?['menId'];
    if (menId == null) return;
    context.push('/billing/$menId/checkout?tipo=$tipo');
  }

  Future<void> _confirmarCancelar() async {
    final sus = _sus!;
    final fecha = (sus['periodoFin'] ?? sus['pruebaFin']) as String?;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Cancelar suscripción?'),
        content: Text(
          'Tu cobro automático se desactivará y tu menú seguirá publicado'
          '${fecha != null ? ' hasta el ${fmtFecha(fecha)}' : ''}. '
          'Después de esa fecha el menú será suspendido automáticamente.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.kRed),
            child: const Text('Sí, cancelar'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _canceling = true);
    try {
      await SuscripcionService.cancelarAlFin(widget.susId);
      await _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString().replaceFirst('Exception: ', '').isEmpty
                  ? 'Error al cancelar la suscripción.'
                  : e.toString().replaceFirst('Exception: ', ''),
            ),
            backgroundColor: AppColors.kRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _canceling = false);
    }
  }

  void _administrarPago() {
    setState(() => _expandAutoCharge = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _autoChargeKey.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 300),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      drawer: const AppSidebar(),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Mi suscripción',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Mis suscripciones',
          onPressed: () => context.go('/suscripcion'),
        ),
        actions: [
          Builder(
            builder: (ctx) {
              final hasDrawer = Scaffold.maybeOf(ctx)?.hasDrawer ?? false;
              if (!hasDrawer) return const SizedBox.shrink();
              return IconButton(
                icon: const Icon(Icons.menu, size: 22),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              );
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(onRefresh: _load, child: _contenido()),
    );
  }

  Widget _contenido() {
    final sus = _sus;
    final estado = sus?['estado'] as String?;
    final hasSus = estado != null && estado.isNotEmpty;
    final pagos =
        (sus?['pagos'] as List?)?.cast<Map<String, dynamic>>() ?? const [];

    return ListView(
      padding: contenidoPadding(context),
      children: [
        if (_error.isNotEmpty) ...[
          _Banner(variant: _Variant.error, message: _error),
          const SizedBox(height: 12),
        ],
        if (hasSus) ...[_resumen(sus!), const SizedBox(height: 16)],
        if (AutoChargeSection.aplica(sus)) ...[
          AutoChargeSection(
            key: _autoChargeKey,
            sus: sus!,
            onRefresh: _load,
            forceExpand: _expandAutoCharge,
          ),
          const SizedBox(height: 16),
        ],
        if (pagos.isNotEmpty)
          _historial(pagos)
        else if (sus != null)
          _Card(
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'No hay pagos registrados para esta suscripción.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.kTextSecondary,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _resumen(Map<String, dynamic> sus) {
    final estado = sus['estado'] as String;
    final tipoPlan = sus['tipoPlan'] as String?;
    final esTrial = tipoPlan == 'trial';
    final acciones = sus['acciones'] as Map?;
    final needsAdquirir = acciones?['mostrarBotonComprar'] == true;
    final needsRenovar = acciones?['mostrarBotonRenovar'] == true;
    final dias = asInt(sus['diasRestantes']) ?? 0;
    final minutos = asInt(sus['minutosRestantes']) ?? 0;
    final tiempo = fmtTiempo(dias, minutos);
    final canceladaAlFin = sus['canceladaAlFin'] == true;

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sus['menuNombre'] as String? ??
                          'Menú #${sus['menId'] ?? ''}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: AppColors.kTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Suscripción #${sus['id']} · ${nombreDelPlan(tipoPlan)}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.kTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              EtiquetaEstado(EstadoSuscripcion.de(estado, esPrueba: esTrial)),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            runSpacing: 12,
            children: [
              _Dato('Plan', esTrial ? 'Prueba gratuita' : (tipoPlan == null ? '—' : nombreDelPlan(tipoPlan))),
              if (fmtUSD(sus['precioActualUsd'] as num?) case final precio?) _Dato('Precio', '$precio al mes'),
              if (sus['periodoInicio'] != null)
                _Dato('Desde', fmtFecha(sus['periodoInicio'] as String?)),
              if (sus['periodoFin'] != null)
                _Dato(
                  'Próxima renovación',
                  fmtFecha(sus['periodoFin'] as String?),
                ),
              if (sus['pruebaInicio'] != null)
                _Dato(
                  'Prueba inició',
                  fmtFecha(sus['pruebaInicio'] as String?),
                ),
              if (sus['pruebaFin'] != null)
                _Dato('Prueba vence', fmtFecha(sus['pruebaFin'] as String?)),
              if (minutos > 0 || dias > 0) _Dato('Tiempo restante', tiempo),
              if (sus['tieneTarjetaGuardada'] == true)
                const _Dato(
                  'Pago guardado',
                  'Tarjeta registrada',
                  color: Color(0xFF4F46E5),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (needsAdquirir)
            _Banner(
              variant: esTrial ? _Variant.warning : _Variant.error,
              message: esTrial
                  ? 'Tu prueba gratuita está por vencer.${minutos > 0 ? ' Quedan $tiempo.' : ''} '
                        'Adquiere un plan para seguir publicado.'
                  : 'Tu menú está suspendido. Adquiere un plan para volver a publicarlo.',
            ),
          if (estado == 'PAYMENT_REMINDER' && !esTrial)
            _Banner(
              variant: _Variant.warning,
              message:
                  'Tu suscripción está por vencer.${minutos > 0 ? ' Quedan $tiempo.' : ''} '
                  'Renueva ahora y los días restantes se suman al nuevo período.',
            ),
          if (estado == 'PAST_DUE')
            _Banner(
              variant: _Variant.warning,
              message:
                  'Suscripción vencida. Tienes $tiempo de gracia antes de la suspensión.',
            ),
          if (estado == 'SUSPENDED')
            const _Banner(
              variant: _Variant.error,
              message:
                  'Tu menú está despublicado. Para reactivarlo, renueva tu suscripción.',
            ),
          if (estado == 'WAITING_ACTIVATION')
            const _Banner(
              variant: _Variant.info,
              spin: true,
              message:
                  'Tu pago fue aprobado. Activando suscripción automáticamente…',
            ),
          if (canceladaAlFin)
            _Banner(
              variant: _Variant.warning,
              icon: Icons.block,
              message:
                  'Cancelación programada — tu menú permanecerá activo hasta el '
                  '${fmtFecha((sus['periodoFin'] ?? sus['pruebaFin']) as String?)}. '
                  'Después será suspendido automáticamente.',
            ),
          if (!canceladaAlFin &&
              estado == 'ACTIVE' &&
              !esTrial &&
              sus['periodoFin'] != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 14,
                    color: Color(0xFF4F46E5),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Suscripción activa${sus['cobroAuto'] == true ? ' — se renovará automáticamente' : ' — vence el ${fmtFecha(sus['periodoFin'] as String?)}'}.',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF4F46E5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (needsAdquirir)
            FilledButton.icon(
              onPressed: () => context.push('/menus/${sus['menId']}/planes'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
              ),
              icon: const Icon(Icons.bolt, size: 16),
              label: const Text('Ver planes disponibles →'),
            ),
          if (needsRenovar) ...[
            if (needsAdquirir) const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => _irACheckout('renovacion'),
              icon: const Icon(Icons.credit_card, size: 16),
              label: const Text('Renovar suscripción'),
            ),
          ],
          if (sus['tieneTarjetaGuardada'] == true && estado == 'ACTIVE')
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _administrarPago,
                icon: const Icon(Icons.settings_outlined, size: 14),
                label: const Text(
                  'Administrar método de pago',
                  style: TextStyle(fontSize: 12),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.kTextSecondary,
                ),
              ),
            ),
          if (!canceladaAlFin &&
              !const [
                'SUSPENDED',
                'CANCELED',
                'WAITING_ACTIVATION',
              ].contains(estado))
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _canceling ? null : _confirmarCancelar,
                icon: _canceling
                    ? const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.block, size: 14),
                label: const Text(
                  'Cancelar suscripción',
                  style: TextStyle(fontSize: 12),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFEF4444),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _historial(List<Map<String, dynamic>> pagos) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.history, size: 16, color: AppColors.kTextMuted),
              SizedBox(width: 6),
              Text(
                'Historial de pagos',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: AppColors.kTextPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final p in pagos) ...[
            _PagoTile(p),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _PagoTile extends StatelessWidget {
  const _PagoTile(this.pago);
  final Map<String, dynamic> pago;

  @override
  Widget build(BuildContext context) {
    final estado = pago['estado'] as String? ?? '';
    final pc =
        _pagoCfg[estado] ??
        (estado, const Color(0xFF475569), const Color(0xFFF1F5F9));
    final metodo = pago['metodo'] as String?;
    final inicio = pago['periodoInicio'] as String?;
    final fin = pago['periodoFin'] as String?;
    final motivo = pago['motivoRechazo'] as String?;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.credit_card,
                    size: 15,
                    color: AppColors.kTextMuted,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            fmtCOP(pago['montoCentavos'] as num?),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.kTextPrimary,
                            ),
                          ),
                          _Pill(pc.$1, pc.$2, pc.$3),
                          if (metodo != null)
                            Text(
                              _metodoLabels[metodo] ?? metodo,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.kTextSecondary,
                              ),
                            ),
                          if (pago['esAuto'] == true)
                            const _Pill(
                              'Auto',
                              AppColors.kBlue,
                              Color(0xFFEEF2FF),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${fmtFecha(pago['creadoEn'] as String?)}'
                        '${inicio != null && fin != null ? ' · ${fmtFecha(inicio)} → ${fmtFecha(fin)}' : ''}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.kTextMuted,
                        ),
                      ),
                      if (motivo != null && motivo.isNotEmpty)
                        Text(
                          motivo,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFFDC2626),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.kCardBorder),
    ),
    child: child,
  );
}

class _Dato extends StatelessWidget {
  const _Dato(this.label, this.value, {this.color = AppColors.kTextPrimary});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    widthFactor: 0.5,
    child: Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.kTextMuted),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill(this.text, this.fg, this.bg);
  final String text;
  final Color fg;
  final Color bg;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg),
    ),
  );
}

enum _Variant { warning, error, info }

class _Banner extends StatelessWidget {
  const _Banner({
    required this.variant,
    required this.message,
    this.icon,
    this.spin = false,
  });
  final _Variant variant;
  final String message;
  final IconData? icon;
  final bool spin;

  @override
  Widget build(BuildContext context) {
    final (border, defIcon) = switch (variant) {
      _Variant.info => (AppColors.kBlue, Icons.autorenew),
      _Variant.warning => (const Color(0xFFF59E0B), Icons.schedule),
      _Variant.error => (const Color(0xFF94A3B8), Icons.info_outline),
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: border, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: spin
                ? SizedBox(
                    width: 13,
                    height: 13,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.kBlue),
                  )
                : Icon(icon ?? defIcon, size: 15, color: AppColors.kTextPrimary),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message, style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.kTextPrimary)),
          ),
        ],
      ),
    );
  }
}
