import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../../../services/google_play_service.dart';
import '../../../services/suscripcion_service.dart';
import '../../../shared/app_colors.dart';
import '../../../shared/responsive.dart';
import '../utils/sus_format.dart';

// Equivalente a src/modules/subscription/pages/CheckoutPage.jsx en React. En la app se paga con
// Google Play, un mes para este menú, al mismo precio que en la web.

enum _Step { select, processing, success, pending, declined }

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({
    super.key,
    required this.menuId,
    this.tipo,
    this.plan,
  });

  final String menuId;
  final String? tipo; // checkout | renovacion | upgrade; null = lo que toque
  final String? plan; // código de plan (ej. 'basic', 'premium')

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  _Step _step = _Step.select;

  // Resultado del pago
  String? _resultMensaje;

  // Error en cualquier paso
  String _error = '';

  // Lo que se va a cobrar, según el backend (el mismo cálculo con el que cobra); null = no se puede pagar
  Map<String, dynamic>? _cobro;
  ProductDetails? _producto;
  String? _precio;
  String? _planNombre;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarMonto();
  }

  Future<void> _cargarMonto() async {
    try {
      final cobro = await SuscripcionService.getCobro(
        widget.menuId,
        tipo: widget.tipo,
        plan: widget.plan,
      );
      // el nombre del plan es solo informativo: si no carga, se muestra el código
      final precio = await SuscripcionService.getPrecio().catchError(
        (_) => <String, dynamic>{},
      );
      final plan = (precio['planes'] as Map?)?[cobro['plan']] as Map?;
      final (producto, enTienda) = await _buscarProducto(cobro);
      if (!mounted) return;
      setState(() {
        _cobro = cobro;
        _producto = producto;
        _precio = enTienda;
        _planNombre = (plan?['nombre'] ?? cobro['plan']) as String?;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cobro = null;
        _cargando = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  /// El producto debe costar lo que calculó Zammpy: si Google aún no tiene el precio de hoy, no se vende.
  Future<(ProductDetails, String)> _buscarProducto(Map<String, dynamic> cobro) async {
    final id = cobro['productoGoogle'] as String?;
    if (id == null || !GooglePlayService.disponible) {
      throw Exception('Los pagos en la app todavía no están disponibles.');
    }
    final producto = await GooglePlayService.producto(id);
    final precio = producto == null ? null : precioEnTienda(cobro, producto);
    if (precio == null) {
      throw Exception('Estamos actualizando el precio de hoy en Google Play. Vuelve a intentarlo en unos minutos.');
    }
    return (producto!, precio);
  }

  Future<void> _pagar() async {
    final cobro = _cobro, producto = _producto;
    if (cobro == null || producto == null) return;
    setState(() {
      _step = _Step.processing;
      _error = '';
    });
    try {
      final pago = await SuscripcionService.iniciarPago(widget.menuId, cobro);
      final r = await GooglePlayService.comprar(producto, pago['referencia'] as String);
      if (!mounted) return;
      setState(() {
        _resultMensaje = r?['mensaje'] as String?;
        _step = switch (r?['status']) {
          null => _Step.select, // canceló en Google Play
          'APPROVED' => _Step.success,
          // REFUND_PENDING: ya estaba pagado y el cobro se reembolsa; no se invita a reintentar
          'PENDING' || 'REFUND_PENDING' => _Step.pending,
          _ => _Step.declined,
        };
      });
    } catch (e) {
      // el precio en pesos pudo cambiar con la tasa del día: se vuelve a leer el que se cobrará
      await _cargarMonto();
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _step = _Step.select;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Pago',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        leading: _step == _Step.success || _step == _Step.processing
            ? const SizedBox.shrink()
            : IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _handleBack,
              ),
      ),
      body: switch (_step) {
        _Step.select when _cargando => const Center(
          child: CircularProgressIndicator(),
        ),
        _Step.select => _SelectStep(
          planNombre: _planNombre,
          precio: _cobro == null ? null : _precio,
          precioUsd: _cobro?['precioUsd'] as num?,
          error: _error,
          onPagar: _pagar,
          onVerPlanes: () => context.go('/menus/${widget.menuId}/planes'),
        ),
        _Step.processing => _ProcessingStep(),
        _Step.success => _ResultStep(
          icon: Icons.check_circle_outline,
          color: const Color(0xFF4F46E5),
          title: '¡Pago aprobado!',
          message: _resultMensaje ?? 'Tu suscripción ha sido activada.',
          onAction: () => context.go('/billing/${widget.menuId}'),
          actionLabel: 'Ver mi suscripción',
        ),
        _Step.pending => _ResultStep(
          icon: Icons.access_time,
          color: const Color(0xFFB45309),
          title: 'Pago pendiente',
          message:
              _resultMensaje ??
              'Estamos verificando tu pago. Te notificaremos cuando se confirme.',
          onAction: () => context.go('/billing/${widget.menuId}'),
          actionLabel: 'Ver mi suscripción',
        ),
        _Step.declined => _ResultStep(
          icon: Icons.cancel_outlined,
          color: const Color(0xFFDC2626),
          title: 'Pago rechazado',
          message:
              _resultMensaje ??
              'El pago no pudo procesarse. Intenta de nuevo.',
          onAction: () => setState(() {
            _step = _Step.select;
            _error = '';
          }),
          actionLabel: 'Intentar de nuevo',
        ),
      },
    );
  }

  void _handleBack() => _step == _Step.declined
      ? setState(() => _step = _Step.select)
      : context.pop();
}

// ── Step: seleccionar método de pago ─────────────────────────────────────────
class _SelectStep extends StatelessWidget {
  const _SelectStep({
    required this.planNombre,
    required this.precio,
    required this.precioUsd,
    required this.error,
    required this.onPagar,
    required this.onVerPlanes,
  });

  final String? planNombre;
  final String? precio;
  final num? precioUsd;
  final String error;
  final VoidCallback onPagar;
  final VoidCallback onVerPlanes;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: contenidoPadding(context, maxWidth: 560, horizontal: 20, top: 20, bottom: 20),
      children: [
        const Icon(Icons.lock_outline, size: 36, color: AppColors.kBlue),
        const SizedBox(height: 14),
        const Text(
          'Un mes de plan para tu menú',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Te avisaremos antes de que venza para renovarlo',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
        ),
        const SizedBox(height: 20),

        // Lo que se va a pagar
        if (precio != null) ...[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.kBlue,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                if (planNombre != null)
                  Text(
                    planNombre!,
                    style: const TextStyle(fontSize: 13, color: Colors.white),
                  ),
                const SizedBox(height: 4),
                Text(
                  precio!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                if (precioUsd != null)
                  Text(
                    'Precio del plan: ${fmtUSD(precioUsd)}. Si renuevas a tiempo conservas tu precio '
                    'en dólares; el valor en tu moneda depende del dólar de ese día.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: Colors.white),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],

        // sin el monto no se puede pagar: primero se ve lo que se cobra
        if (precio == null)
          FilledButton(
            onPressed: onVerPlanes,
            style: FilledButton.styleFrom(backgroundColor: AppColors.kBlue),
            child: const Text('Ver planes'),
          )
        else
          FilledButton(
            onPressed: onPagar,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.kBlue,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Pagar con Google Play',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),

        if (error.isNotEmpty) ...[
          const SizedBox(height: 16),
          _ErrorBanner(error: error),
        ],

        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock, size: 12, color: Color(0xFF94A3B8)),
            const SizedBox(width: 4),
            const Text(
              'Pago seguro con Google Play',
              style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Step: procesando ─────────────────────────────────────────────────────────
class _ProcessingStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularProgressIndicator(),
        SizedBox(height: 20),
        Text(
          'Procesando pago...',
          style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
        ),
      ],
    ),
  );
}

// ── Step: resultado (success / pending / declined) ────────────────────────────
class _ResultStep extends StatelessWidget {
  const _ResultStep({
    required this.icon,
    required this.color,
    required this.title,
    required this.message,
    required this.onAction,
    required this.actionLabel,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String message;
  final VoidCallback onAction;
  final String actionLabel;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: color),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onAction,
              style: FilledButton.styleFrom(
                backgroundColor: color,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                actionLabel,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// ── Banner de error ──────────────────────────────────────────────────────────
class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.error});
  final String error;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFFEF2F2),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0xFFFCA5A5)),
    ),
    child: Row(
      children: [
        const Icon(Icons.error_outline, size: 14, color: Color(0xFFDC2626)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            error,
            style: const TextStyle(fontSize: 12, color: Color(0xFF991B1B)),
          ),
        ),
      ],
    ),
  );
}
