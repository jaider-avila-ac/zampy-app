import 'package:flutter/material.dart';

import '../../../services/suscripcion_service.dart';
import '../../../shared/app_colors.dart';
import '../../../shared/confirmar_dialog.dart';
import '../utils/sus_format.dart';

// Equivalente a src/modules/subscription/components/AutoChargeSection.jsx en React.
// En la app se paga con Google Play mes a mes: aquí solo se administra la tarjeta que se guardó
// en la web (activar o desactivar el cobro automático y eliminarla).

String _msg(Object e) => e.toString().replaceFirst('Exception: ', '');

class AutoChargeSection extends StatefulWidget {
  const AutoChargeSection({
    super.key,
    required this.sus,
    required this.onRefresh,
    this.forceExpand = false,
  });

  final Map<String, dynamic> sus;
  final Future<void> Function() onRefresh;
  final bool forceExpand;

  /// Solo con tarjeta guardada, en planes pagos y estados donde tiene sentido renovar.
  static bool aplica(Map<String, dynamic>? sus) =>
      sus != null &&
      sus['tieneTarjetaGuardada'] == true &&
      sus['tipoPlan'] != 'trial' &&
      const ['ACTIVE', 'PAYMENT_REMINDER', 'PAST_DUE'].contains(sus['estado']);

  @override
  State<AutoChargeSection> createState() => _AutoChargeSectionState();
}

class _AutoChargeSectionState extends State<AutoChargeSection> {
  bool _expanded = false;
  bool _toggling = false;
  bool _deleting = false;
  String? _error;

  String get _susId => widget.sus['id']?.toString() ?? '';
  bool get _cobroActivo => widget.sus['cobroAuto'] == true;

  @override
  void initState() {
    super.initState();
    _expanded = widget.forceExpand;
  }

  @override
  void didUpdateWidget(covariant AutoChargeSection old) {
    super.didUpdateWidget(old);
    if (widget.forceExpand && !old.forceExpand) _expanded = true;
  }

  Future<void> _toggle() async {
    setState(() {
      _error = null;
      _toggling = true;
    });
    try {
      await SuscripcionService.toggleCobroAuto(_susId, !_cobroActivo);
      await widget.onRefresh();
    } catch (e) {
      if (mounted) setState(() => _error = _msg(e));
    } finally {
      if (mounted) setState(() => _toggling = false);
    }
  }

  Future<void> _eliminar() async {
    final ok = await confirmar(
      context,
      const Confirmacion(
        '¿Eliminar la tarjeta guardada?',
        'Se desactivará el cobro automático. Tendrás que renovar tu plan cada mes.',
        'Eliminar tarjeta',
        peligro: true,
      ),
    );
    if (!ok || !mounted) return;
    setState(() {
      _error = null;
      _deleting = true;
    });
    try {
      await SuscripcionService.eliminarFuentePago(_susId);
      await widget.onRefresh();
    } catch (_) {
      if (mounted) setState(() => _error = 'No se pudo eliminar la tarjeta.');
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final subLabel = _cobroActivo
        ? 'Activo — se cobra automáticamente al vencer'
        : 'Desactivado — tarjeta guardada disponible';

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.kCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.autorenew,
                    size: 17,
                    color: _cobroActivo
                        ? const Color(0xFF4F46E5)
                        : AppColors.kTextMuted,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Renovación automática',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.kTextPrimary,
                          ),
                        ),
                        Text(
                          subLabel,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.kTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: _cobroActivo
                          ? const Color(0xFFEEF2FF)
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      _cobroActivo ? 'ON' : 'OFF',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _cobroActivo
                            ? const Color(0xFF4338CA)
                            : AppColors.kTextSecondary,
                      ),
                    ),
                  ),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    size: 18,
                    color: AppColors.kTextMuted,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _contenido(),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _contenido() {
    const small = TextStyle(fontSize: 12, color: AppColors.kTextSecondary);
    return [
      if (_error != null) ...[
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF2F2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            _error!,
            style: const TextStyle(fontSize: 12, color: Color(0xFFDC2626)),
          ),
        ),
        const SizedBox(height: 10),
      ],
      Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            border: Border.all(color: AppColors.kCardBorder),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.credit_card,
                size: 16,
                color: AppColors.kTextMuted,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tarjeta guardada',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.kTextPrimary,
                      ),
                    ),
                    Text(
                      'Registrada en Wompi para cobros automáticos',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.kTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
              _deleting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : IconButton(
                      tooltip: 'Eliminar tarjeta',
                      onPressed: _eliminar,
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 18,
                        color: AppColors.kTextMuted,
                      ),
                    ),
            ],
          ),
        ),
        const SizedBox(height: 10),
      if (widget.sus['precioActualUsd'] case final num usd when usd > 0) ...[
        Text(
          'Tu plan es de ${fmtUSD(usd)} al mes. El valor en pesos se calcula con el dólar del día '
          'del cobro, así que puede variar un poco cada mes.',
          style: small,
        ),
        const SizedBox(height: 10),
      ],
      _cobroActivo
            ? OutlinedButton.icon(
                onPressed: _toggling ? null : _toggle,
                icon: _spinnerOr(Icons.autorenew, dark: true),
                label: const Text('Desactivar cobro automático'),
              )
            : FilledButton.icon(
                onPressed: _toggling ? null : _toggle,
                icon: _spinnerOr(Icons.autorenew),
                label: const Text('Activar cobro automático'),
              ),
    ];
  }

  Widget _spinnerOr(IconData icon, {bool dark = false}) => _toggling
      ? SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: dark ? AppColors.kBlue : Colors.white,
          ),
        )
      : Icon(icon, size: 15);
}

