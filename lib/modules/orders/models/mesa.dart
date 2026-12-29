import 'pedido_negocio.dart' show textoONulo, toNum;

/// El QR de una mesa activada: cuántas personas lo usan y cuántas pueden.
class QrActivo {
  const QrActivo({required this.personas, required this.cupo});

  final int personas;
  final int cupo;
}

/// Una mesa del menú, como la ven quien las administra y el mesero. Se identifica por su código.
class Mesa {
  const Mesa({
    required this.codigo,
    required this.nombre,
    this.capacidad,
    this.activo = true,
    this.pedidosActivos = 0,
    this.pedidosListos = 0,
    this.abiertaPorOtro = false,
    this.atendidaPor,
    this.cuentasAbiertas = 0,
    this.qr,
    this.qrActivo,
  });

  final String codigo;
  final String nombre;
  final int? capacidad;
  final bool activo;
  final int pedidosActivos; // por entregar, contando los listos
  final int pedidosListos; // los que la cocina ya terminó
  final bool abiertaPorOtro; // la atiende otro mesero: no se puede abrir
  final String? atendidaPor;
  final int cuentasAbiertas; // varias si se dividió la cuenta
  final String? qr; // código del enlace impreso: solo llega a quien administra las mesas
  final QrActivo? qrActivo; // null = bloqueado

  /// Con una cuenta abierta no se puede eliminar ni dejar de usar.
  bool get ocupada => cuentasAbiertas > 0;

  factory Mesa.fromJson(Map<String, dynamic> j) {
    final qr = j['qrActivo'];
    return Mesa(
      codigo: '${j['codigo'] ?? ''}',
      nombre: textoONulo(j['nombre']) ?? 'Mesa',
      capacidad: j['capacidad'] == null ? null : toNum(j['capacidad']).toInt(),
      activo: j['activo'] != false,
      pedidosActivos: toNum(j['pedidosActivos']).toInt(),
      pedidosListos: toNum(j['pedidosListos']).toInt(),
      abiertaPorOtro: j['abiertaPorOtro'] == true,
      atendidaPor: textoONulo(j['abiertaPorMeseroNombre']),
      cuentasAbiertas: j['cuentasAbiertas'] is List ? (j['cuentasAbiertas'] as List).length : 0,
      qr: textoONulo(j['qr']),
      qrActivo: qr is Map ? QrActivo(personas: toNum(qr['personas']).toInt(), cupo: toNum(qr['cupo']).toInt()) : null,
    );
  }
}

/// "3 pedidos", "1 pedido".
String cuantosPedidos(int n) => '$n ${n == 1 ? 'pedido' : 'pedidos'}';

/// Orden natural de los nombres: "Mesa 2" antes que "Mesa 10".
int compararNombres(String a, String b) {
  final partes = RegExp(r'\d+|\D+');
  final pa = partes.allMatches(a.toLowerCase()).map((m) => m[0]!).toList();
  final pb = partes.allMatches(b.toLowerCase()).map((m) => m[0]!).toList();
  for (var i = 0; i < pa.length && i < pb.length; i++) {
    final na = BigInt.tryParse(pa[i]), nb = BigInt.tryParse(pb[i]);
    final c = na != null && nb != null ? na.compareTo(nb) : pa[i].compareTo(pb[i]);
    if (c != 0) return c;
  }
  return pa.length - pb.length;
}
