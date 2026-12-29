import '../utils/estado_pedido.dart' show estadoAbierto;
import 'pedido_negocio.dart' show textoONulo, toNum;

// Una cuenta (orden) de mesa: sus rondas, los ajustes auditados y los movimientos de pago. Viaja por su código y el
// de su mesa.

List<Map<String, dynamic>> _lista(dynamic v) =>
    v is List ? v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : const [];

/// Envía un pedido nuevo a la cuenta que se está viendo. Lanza si falla.
typedef EnviarItems = Future<void> Function(String requestId, List<Map<String, dynamic>> items);

class ItemRonda {
  const ItemRonda({
    this.codigo = '',
    required this.cantidad,
    required this.nombre,
    this.prodCodigo,
    this.adicionDe,
    this.precioUnit = 0,
    this.detalle,
    this.nota,
  });

  final String codigo;
  final String? prodCodigo;
  final String? adicionDe; // código del plato al que se le agregó
  final int cantidad;
  final String nombre;
  final num precioUnit;
  final String? detalle;
  final String? nota;

  factory ItemRonda.fromJson(Map<String, dynamic> j) => ItemRonda(
        codigo: '${j['codigo'] ?? ''}',
        prodCodigo: textoONulo(j['prodCodigo']),
        adicionDe: textoONulo(j['adicionDe']),
        cantidad: toNum(j['cantidad'] ?? 1).toInt(),
        nombre: textoONulo(j['prodNombre']) ?? '—',
        precioUnit: toNum(j['precioUnit']),
        detalle: textoONulo(j['detalle']),
        nota: textoONulo(j['nota']),
      );
}

class RondaCuenta {
  const RondaCuenta({
    this.codigo = '',
    required this.estado,
    required this.total,
    this.nota,
    this.persona,
    this.items = const [],
    this.creadoEn,
    this.mesaNombre,
  });

  final String codigo;
  final String estado; // pendiente | en_proceso | listo | entregado | cancelado
  final String? persona; // quien lo pidió desde su celular
  final num total;
  final String? nota;
  final List<ItemRonda> items;
  final DateTime? creadoEn;
  final String? mesaNombre; // solo en el historial del mesero

  /// Falta entregarla o cancelarla.
  bool get abierta => estadoAbierto(estado);

  factory RondaCuenta.fromJson(Map<String, dynamic> j) => RondaCuenta(
        codigo: '${j['codigo'] ?? j['id'] ?? ''}',
        estado: '${j['estado'] ?? ''}',
        total: toNum(j['total']),
        nota: textoONulo(j['nota']),
        persona: textoONulo(j['persona']),
        items: _lista(j['items']).map(ItemRonda.fromJson).toList(),
        creadoEn: DateTime.tryParse('${j['creadoEn'] ?? ''}'),
        mesaNombre: textoONulo(j['mesaNombre']),
      );
}

/// Cargo o descuento auditado (no altera la cuenta original).
class AjusteCuenta {
  const AjusteCuenta({required this.esCargo, required this.valor, required this.motivo, this.actor});

  final bool esCargo;
  final num valor;
  final String motivo;
  final String? actor;

  factory AjusteCuenta.fromJson(Map<String, dynamic> j) => AjusteCuenta(
        esCargo: j['tipo'] == 'CARGO',
        valor: toNum(j['valor']),
        motivo: textoONulo(j['motivo']) ?? '',
        actor: textoONulo(j['actorNombre']),
      );
}

/// Abono (cobro) o reverso (devolución) auditado.
class PagoCuenta {
  const PagoCuenta({required this.esAbono, required this.medio, required this.valor, this.actor});

  final bool esAbono;
  final String medio;
  final num valor;
  final String? actor;

  factory PagoCuenta.fromJson(Map<String, dynamic> j) => PagoCuenta(
        esAbono: j['tipo'] == 'ABONO',
        medio: '${j['medio'] ?? ''}',
        valor: toNum(j['valor']),
        actor: textoONulo(j['actorNombre']),
      );
}

class CuentaMesa {
  const CuentaMesa({
    required this.codigo,
    required this.mesaCodigo,
    required this.mesaNombre,
    this.abierta = false,
    required this.total,
    this.totalEnCurso = 0,
    this.totalAjustes = 0,
    this.qrDePuntos = false,
    required this.saldoPendiente,
    this.totalPagado = 0,
    this.referencia,
    this.meseroNombre,
    this.abiertaEn,
    this.cerradaEn,
    this.rondas = const [],
    this.ajustes = const [],
    this.pagos = const [],
  });

  final String codigo;
  final String mesaCodigo;
  final String mesaNombre;
  final String? referencia; // cuenta dividida ("Juan", "Cuenta 2"…)
  final String? meseroNombre;
  final DateTime? abiertaEn;
  final DateTime? cerradaEn;
  final bool abierta;
  final num total; // lo entregado, con sus correcciones
  final num totalEnCurso; // también lo que aún no se ha servido, sin correcciones
  final num totalAjustes;
  final bool qrDePuntos; // el cliente todavía puede sumar los puntos de esta cuenta
  final num saldoPendiente;
  final num totalPagado;
  final List<RondaCuenta> rondas;
  final List<AjusteCuenta> ajustes;
  final List<PagoCuenta> pagos;

  /// Lo que vale la cuenta. Mientras está abierta cuenta también lo que aún no se ha servido.
  num get valor => abierta ? totalEnCurso + totalAjustes : total;

  /// Lo que falta por pagar; negativo si se pagó de más.
  num get falta => valor - totalPagado;

  factory CuentaMesa.fromJson(Map<String, dynamic> j) => CuentaMesa(
        codigo: '${j['codigo'] ?? j['id'] ?? ''}',
        mesaCodigo: '${j['mesaCodigo'] ?? j['mesaId'] ?? ''}',
        mesaNombre: textoONulo(j['mesaNombre']) ?? 'Mesa',
        referencia: textoONulo(j['referencia']),
        meseroNombre: textoONulo(j['meseroNombre']),
        abiertaEn: DateTime.tryParse('${j['abiertaEn'] ?? ''}'),
        cerradaEn: DateTime.tryParse('${j['cerradaEn'] ?? ''}'),
        abierta: j['estado'] == 'abierta',
        total: toNum(j['total']),
        totalEnCurso: toNum(j['totalEnCurso']),
        totalAjustes: toNum(j['totalAjustes']),
        qrDePuntos: j['qrDePuntos'] == true,
        saldoPendiente: toNum(j['saldoPendiente']),
        totalPagado: toNum(j['totalPagado']),
        rondas: _lista(j['rondas']).map(RondaCuenta.fromJson).toList(),
        ajustes: _lista(j['ajustes']).map(AjusteCuenta.fromJson).toList(),
        pagos: _lista(j['pagos']).map(PagoCuenta.fromJson).toList(),
      );
}

class VentaMesero {
  const VentaMesero(this.codigo, this.nombre, this.total);

  final String codigo;
  final String nombre;
  final num total;

  factory VentaMesero.fromJson(Map<String, dynamic> j) =>
      VentaMesero('${j['meseroCodigo'] ?? ''}', textoONulo(j['meseroNombre']) ?? 'Mesero', toNum(j['total']));
}
