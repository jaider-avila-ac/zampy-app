import 'package:flutter/foundation.dart';

import '../../../services/live_editor_service.dart';
import '../../../services/suscripcion_service.dart';
import '../utils/plan_vista.dart';
import '../utils/sus_format.dart';

/// Los planes que puede elegir un menú y cuál lleva elegido (equivale a usePlanes.js).
class UsePlanes extends ChangeNotifier {
  UsePlanes(this.menuId);

  final String menuId;
  List<PlanVista> planes = const [];
  PlanVista? suficiente;
  PlanVista? elegido;
  Map<String, dynamic>? _sub;
  Map<String, dynamic> _precio = const {};
  bool cargando = true;
  bool activandoPrueba = false;
  String error = '';
  bool _cerrado = false;

  String get _estado => _sub?['estado'] as String? ?? '';
  bool get vencida => _estado == 'PAST_DUE';
  bool get primeraVez => _estado.isEmpty && _sub?['trialUsado'] != true;

  /// Ya tiene un plan pagado al día. La prueba por vencer sí puede elegir: es justo cuando toca comprarlo.
  bool get yaTienePlan =>
      const {'ACTIVE', 'WAITING_ACTIVATION'}.contains(_estado) ||
      (_estado == 'PAYMENT_REMINDER' && _sub?['tipoPlan'] != 'trial');

  /// Cuánto dura la prueba ("15 días"); null si no puede usarla.
  String? get prueba {
    final minutos = asInt(((_precio['planes'] as Map?)?['trial'] as Map?)?['duracionMinutos']) ?? 0;
    return primeraVez && minutos > 0 ? fmtTiempo(null, minutos) : null;
  }

  String? get promo => (_precio['promo'] as Map?)?['mensaje'] as String?;

  Future<void> cargar() async {
    cargando = true;
    error = '';
    _avisar();
    try {
      final (precio, sub, compat) = await (
        SuscripcionService.getPrecio(),
        SuscripcionService.getMiSuscripcion(menuId).catchError((_) => null as Map<String, dynamic>?),
        // si no carga, el servidor igual impide pagar un plan en el que el menú no cabe
        SuscripcionService.getCompatibilidad(menuId).catchError((_) => <Map<String, dynamic>>[]),
      ).wait;
      _precio = precio;
      _sub = sub;
      planes = [
        for (final MapEntry(:key, :value) in ((precio['planes'] as Map?) ?? const {}).entries)
          // vencida: solo se renueva el plan contratado, al precio con el que se contrató
          if (key != 'trial' && (!vencida || key == sub?['tipoPlan']))
            PlanVista(
              '$key',
              Map<String, dynamic>.from(value as Map),
              compat: compat.where((c) => c['plan'] == key).firstOrNull,
              vencida: vencida,
              usdContratado: sub?['precioActualUsd'] as num?,
            ),
      ];
      suficiente = planes.length > 1 ? PlanVista.suficiente(planes) : null;
      elegido = suficiente ?? planes.where((p) => p.cabe).firstOrNull;
    } catch (_) {
      error = 'No se pudieron cargar los planes. Revisa tu conexión e inténtalo de nuevo.';
    }
    cargando = false;
    _avisar();
  }

  void elegir(PlanVista plan) {
    if (!plan.cabe) return;
    elegido = plan;
    _avisar();
  }

  /// Publica con la prueba gratis. Lanza si el servidor no la acepta.
  Future<void> usarPrueba() async {
    activandoPrueba = true;
    _avisar();
    try {
      await LiveEditorService.publish(menuId, trial: true);
    } finally {
      activandoPrueba = false;
      _avisar();
    }
  }

  String get rutaDePago => vencida
      ? '/billing/$menuId/checkout?tipo=renovacion'
      : '/billing/$menuId/checkout?tipo=checkout&plan=${elegido!.codigo}';

  void _avisar() {
    if (!_cerrado) notifyListeners();
  }

  @override
  void dispose() {
    _cerrado = true;
    super.dispose();
  }
}
