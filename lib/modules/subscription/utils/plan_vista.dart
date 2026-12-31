import 'sus_format.dart';

/// Un plan de pago como lo manda GET /suscripciones/precio, listo para mostrarlo (equivale a planVista.js).
class PlanVista {
  PlanVista(this.codigo, this._j, {Map<String, dynamic>? compat, this.usdContratado, this.vencida = false}) : _compat = compat;

  final String codigo;
  final Map<String, dynamic> _j;
  final Map<String, dynamic>? _compat;

  /// Al renovar se cobra el precio en dólares con el que se contrató, no el de hoy.
  final num? usdContratado;
  final bool vencida;

  int _n(String campo) => (_j[campo] as num?)?.toInt() ?? 0;
  bool _si(String campo) => _j[campo] == true;

  /// Sin la palabra "Plan", que ya dice la pantalla.
  late final String nombre = ((_j['nombre'] as String?) ?? codigo).replaceFirst(RegExp(r'^plan\s+', caseSensitive: false), '');
  String? get etiqueta => _j['etiqueta'] as String? ?? (_si('popular') ? 'Más popular' : null);

  /// Solo en dólares: el valor en la moneda de cada persona sale al pagar. Null si se contrató sin precio en dólares.
  String? get precio => fmtUSD(vencida ? usdContratado : _j['precioUsd'] as num?);

  int get productos => _n('limite');
  int get categorias => _n('limiteCategorias');
  int get mesas => _n('limiteMesas');

  /// Lo que se compara entre planes. Un número, sí o no.
  Map<String, Object> get comparables => {
        'Productos': productos,
        'Categorías': categorias,
        'Colaboradores': _n('limiteColaboradores'),
        'Repartidores': _n('limiteRepartidores'),
        'Pedidos y cocina': _si('pedidosHabilitados'),
        'Mesas con QR': mesas,
        'Meseros': _n('limiteMeseros'),
        'Cuentas separadas': _si('cuentasSeparadas'),
        'Puntos y premios': _si('puntosHabilitados'),
      };

  /// Lo que incluye, en frases.
  List<String> get incluye => [
        '$categorias categorías',
        if (_si('pedidosHabilitados')) 'Pedidos y pantalla de cocina',
        if (mesas > 0) '$mesas mesas que piden con QR',
        if (_n('limiteMeseros') > 0) '${_n('limiteMeseros')} meseros',
        if (_si('cuentasSeparadas')) 'Cuentas separadas por mesa',
        if (_si('puntosHabilitados')) 'Puntos y premios para clientes frecuentes',
        '${_n('limiteColaboradores')} colaboradores',
        '${_n('limiteRepartidores')} repartidores',
        ...?(_j['beneficios'] as List?)?.whereType<String>(),
      ];

  /// Para qué sirve, según lo que suma frente al plan [anterior].
  String resumen(PlanVista? anterior) {
    if (mesas == 0) return 'Tu carta digital y tus domicilios';
    if (anterior == null || anterior.mesas == 0) return 'Suma mesas, meseros y clientes frecuentes';
    return 'Lo mismo que ${anterior.nombre}, para cartas más grandes';
  }

  /// Falso solo si el servidor dice que el menú no cabe.
  bool get cabe => _compat?['compatible'] != false;
  bool get _sabeSiCabe => _compat?['compatible'] == true;

  List<String> get excesos => [
        for (final e in ((_compat?['excesos'] as List?) ?? const []).whereType<Map>())
          'Tienes ${e['actual']} ${e['etiqueta']} y permite ${e['limite']}',
      ];

  /// Los planes que se pagan, en el orden de GET /suscripciones/precio.
  static List<PlanVista> dePago(
    Map<String, dynamic> precio, {
    List<Map<String, dynamic>> compat = const [],
    bool vencida = false,
    num? usdContratado,
  }) => [
        for (final MapEntry(:key, :value) in ((precio['planes'] as Map?) ?? const {}).entries)
          if (key != 'trial')
            PlanVista(
              '$key',
              Map<String, dynamic>.from(value as Map),
              compat: compat.where((c) => c['plan'] == key).firstOrNull,
              vencida: vencida,
              usdContratado: usdContratado,
            ),
      ];

  /// El más pequeño en el que cabe el menú; null si no se sabe.
  static PlanVista? suficiente(List<PlanVista> planes) => planes.where((p) => p._sabeSiCabe).firstOrNull;
}
