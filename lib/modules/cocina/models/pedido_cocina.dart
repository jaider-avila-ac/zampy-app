import '../../orders/models/pedido_negocio.dart' show textoONulo, toNum;

// Un pedido en la pantalla de cocina (GET /cocina/{menú}/pedidos): qué preparar, para quién y cuánto vale.

/// Lo elegido en un producto: "Tamaño", "Sin", "Adiciones" o el nombre de un grupo de opciones, y qué se eligió.
class OpcionCocina {
  const OpcionCocina(this.titulo, this.valor);

  final String titulo;
  final String valor;

  factory OpcionCocina.fromJson(Map<String, dynamic> j) => OpcionCocina('${j['titulo'] ?? ''}', '${j['valor'] ?? ''}');
}

class ItemCocina {
  const ItemCocina({
    required this.nombre,
    required this.cantidad,
    required this.precioUnit,
    this.opciones = const [],
    this.nota,
    this.adicion = false,
  });

  final String nombre;
  final int cantidad;
  final num precioUnit;
  final List<OpcionCocina> opciones;
  final String? nota;
  final bool adicion; // se agrega a un plato que ya se había pedido

  factory ItemCocina.fromJson(Map<String, dynamic> j) => ItemCocina(
        nombre: '${j['nombre'] ?? ''}',
        cantidad: toNum(j['cantidad'] ?? 1).toInt(),
        precioUnit: toNum(j['precioUnit']),
        opciones: [
          if (j['opciones'] is List)
            for (final o in (j['opciones'] as List).whereType<Map>()) OpcionCocina.fromJson(Map<String, dynamic>.from(o)),
        ],
        nota: textoONulo(j['nota']),
        adicion: j['adicion'] == true,
      );
}

/// A dónde va un domicilio y quién lo lleva. Solo le llega al dueño y a los editores.
class EntregaCocina {
  const EntregaCocina({this.telefono, this.direccion, this.referencia, this.repartidorCodigo, this.repartidorNombre});

  final String? telefono;
  final String? direccion;
  final String? referencia;
  final String? repartidorCodigo;
  final String? repartidorNombre;

  factory EntregaCocina.fromJson(Map<String, dynamic> j) => EntregaCocina(
        telefono: textoONulo(j['telefono']),
        direccion: textoONulo(j['direccion']),
        referencia: textoONulo(j['referencia']),
        repartidorCodigo: textoONulo(j['repartidorCodigo']),
        repartidorNombre: textoONulo(j['repartidorNombre']),
      );
}

class PedidoCocina {
  const PedidoCocina({
    required this.esDomicilio,
    required this.codigo,
    required this.estado,
    required this.titulo,
    required this.total,
    required this.items,
    this.cuenta,
    this.persona,
    this.nota,
    this.creadoEn,
    this.entrega,
  });

  final bool esDomicilio; // si no, es una ronda de una mesa
  final String codigo;
  final String estado; // pendiente | en_proceso | listo
  final String titulo;
  final String? cuenta; // lo que el mesero anotó al abrir una cuenta aparte
  final String? persona;
  final String? nota;
  final DateTime? creadoEn;
  final num total;
  final List<ItemCocina> items;
  final EntregaCocina? entrega;

  factory PedidoCocina.fromJson(Map<String, dynamic> j) => PedidoCocina(
        esDomicilio: j['origen'] == 'domicilio',
        codigo: '${j['codigo'] ?? ''}',
        estado: '${j['estado'] ?? 'pendiente'}',
        titulo: '${j['titulo'] ?? ''}',
        cuenta: textoONulo(j['cuenta']),
        persona: textoONulo(j['persona']),
        nota: textoONulo(j['nota']),
        creadoEn: DateTime.tryParse('${j['creadoEn'] ?? ''}'),
        total: toNum(j['total']),
        items: [
          if (j['items'] is List)
            for (final i in (j['items'] as List).whereType<Map>()) ItemCocina.fromJson(Map<String, dynamic>.from(i)),
        ],
        entrega: j['entrega'] is Map ? EntregaCocina.fromJson(Map<String, dynamic>.from(j['entrega'] as Map)) : null,
      );
}
