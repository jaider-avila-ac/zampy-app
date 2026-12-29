import 'dart:convert';

// Un pedido de cliente tal como lo ve el negocio (GET /pedidos/menu/{menú}). Se identifica por su código.

num toNum(dynamic v) => v is num ? v : num.tryParse('$v') ?? 0;

/// El texto sin espacios sobrantes, o null si viene vacío.
String? textoONulo(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

/// Un ítem del pedido: el contenido que armó el cliente (tamaño, personalización, adiciones, grupos) más el precio.
class ItemPedido {
  const ItemPedido({
    required this.nombre,
    required this.cantidad,
    required this.subtotal,
    this.tamano,
    this.sinIngredientes = const [],
    this.adiciones = const [],
    this.grupos = const [],
    this.nota,
  });

  final String nombre;
  final int cantidad;
  final num subtotal;
  final String? tamano;
  final List<String> sinIngredientes; // los que el cliente pidió quitar
  final List<String> adiciones;
  final List<(String, String)> grupos; // (nombre del grupo, opciones elegidas)
  final String? nota;

  static List<String> _labels(dynamic v) => v is List
      ? v.map((e) => e is Map ? textoONulo(e['label']) : textoONulo(e)).whereType<String>().toList()
      : const [];

  factory ItemPedido.fromJson(Map<String, dynamic> j) {
    final precio = j['priceBreakdown'] is Map ? j['priceBreakdown'] as Map : const {};
    final size = j['size'];
    return ItemPedido(
      nombre: textoONulo(j['productName']) ?? textoONulo(j['name']) ?? '—',
      cantidad: toNum(j['quantity'] ?? 1).toInt(),
      subtotal: toNum(precio['subtotal']),
      tamano: size is Map ? textoONulo(size['label']) : null,
      sinIngredientes: _labels(j['ingredients']),
      adiciones: _labels(j['extras']),
      grupos: [
        if (j['grupos'] is List)
          for (final g in (j['grupos'] as List).whereType<Map>())
            (
              textoONulo(g['name']) ?? textoONulo(g['grupoLabel']) ?? 'Grupo',
              g['selectedItems'] is List
                  ? (g['selectedItems'] as List).join(', ')
                  : _labels(g['opciones']).join(', '),
            ),
      ],
      nota: textoONulo(j['note']),
    );
  }
}

/// Los ítems llegan como lista o, en pedidos antiguos, como JSON en texto.
List<ItemPedido> itemsDePedido(dynamic raw) {
  var lista = raw;
  if (raw is String) {
    try {
      lista = jsonDecode(raw);
    } catch (_) {
      return const [];
    }
  }
  return lista is List
      ? lista.whereType<Map>().map((e) => ItemPedido.fromJson(Map<String, dynamic>.from(e))).toList()
      : const [];
}

/// "2× Hamburguesa, 1× Papas": los dos primeros ítems.
String resumenItems(List<ItemPedido> items) =>
    items.take(2).map((i) => '${i.cantidad}× ${i.nombre}').join(', ');

class PedidoNegocio {
  const PedidoNegocio({
    required this.codigo,
    required this.estado,
    required this.total,
    required this.items,
    this.valorPagado,
    this.creadoEn,
    this.clienteNombre,
    this.clienteTelefono,
    this.direccion,
    this.direccionReferencia,
    this.repartidorCodigo,
    this.repartidorNombre,
  });

  final String codigo;
  final String estado; // pendiente | en_proceso | listo | entregado | cancelado
  final num total;
  final num? valorPagado;
  final List<ItemPedido> items;
  final DateTime? creadoEn;
  final String? clienteNombre;
  final String? clienteTelefono;
  final String? direccion;
  final String? direccionReferencia;
  final String? repartidorCodigo;
  final String? repartidorNombre;

  /// Falta entregarlo o cancelarlo.
  bool get abierto => estado != 'entregado' && estado != 'cancelado';

  factory PedidoNegocio.fromJson(Map<String, dynamic> j) => PedidoNegocio(
        codigo: '${j['codigo'] ?? j['id'] ?? ''}',
        estado: '${j['estado'] ?? 'pendiente'}',
        total: toNum(j['total']),
        valorPagado: j['valorPagado'] == null ? null : toNum(j['valorPagado']),
        items: itemsDePedido(j['items']),
        creadoEn: DateTime.tryParse('${j['creadoEn'] ?? ''}'),
        clienteNombre: textoONulo(j['usrNombre']),
        clienteTelefono: textoONulo(j['usrTelefono']),
        direccion: textoONulo(j['usrDireccion']),
        direccionReferencia: textoONulo(j['usrDireccionReferencia']),
        repartidorCodigo: textoONulo(j['repartidorCodigo'] ?? j['repartidorId']),
        repartidorNombre: textoONulo(j['repartidorNombre']),
      );

  PedidoNegocio conValorPagado(num valor) => PedidoNegocio(
        codigo: codigo,
        estado: estado,
        total: total,
        valorPagado: valor,
        items: items,
        creadoEn: creadoEn,
        clienteNombre: clienteNombre,
        clienteTelefono: clienteTelefono,
        direccion: direccion,
        direccionReferencia: direccionReferencia,
        repartidorCodigo: repartidorCodigo,
        repartidorNombre: repartidorNombre,
      );
}

/// Cómo terminaron los pedidos de todo el rango (no solo de la página cargada).
class MetricasPedidos {
  const MetricasPedidos({this.entregados = 0, this.cancelados = 0});

  final int entregados;
  final int cancelados;

  factory MetricasPedidos.fromJson(Map<String, dynamic> j) => MetricasPedidos(
        entregados: toNum(j['cantEntregados']).toInt(),
        cancelados: toNum(j['cantCancelados']).toInt(),
      );
}

class Repartidor {
  const Repartidor(this.codigo, this.nombre);

  final String codigo;
  final String nombre;

  factory Repartidor.fromJson(Map<String, dynamic> j) =>
      Repartidor('${j['codigo'] ?? ''}', textoONulo(j['nombre']) ?? 'Repartidor');
}

/// Venta total del rango: pedidos de cliente entregados + cuentas de mesa.
class ResumenVentas {
  const ResumenVentas({this.totalVentas = 0, this.totalPedidos = 0, this.totalCuentas = 0});

  final num totalVentas;
  final num totalPedidos;
  final num totalCuentas;

  factory ResumenVentas.fromJson(Map<String, dynamic> j) => ResumenVentas(
        totalVentas: toNum(j['totalVentas']),
        totalPedidos: toNum(j['totalPedidos']),
        totalCuentas: toNum(j['totalCuentas']),
      );
}
