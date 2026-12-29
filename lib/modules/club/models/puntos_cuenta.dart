import '../../orders/models/pedido_negocio.dart' show textoONulo, toNum;

enum EstadoPuntos { disponible, mia, usado }

typedef LineaPedido = ({int cantidad, String nombre, num total});

/// Lo que abre el QR de puntos del mesero: el pedido que le anotó al cliente y si todavía da puntos.
class PuntosCuenta {
  const PuntosCuenta({
    required this.estado,
    required this.menuCodigo,
    required this.menuSlug,
    required this.negocio,
    required this.mesa,
    this.logoUrl,
    this.pagada = false,
    this.pedido = const [],
    this.valor = 0,
  });

  final EstadoPuntos estado;
  final String menuCodigo;
  final String menuSlug;
  final String negocio;
  final String mesa;
  final String? logoUrl;
  final bool pagada;
  final List<LineaPedido> pedido;
  final num valor;

  factory PuntosCuenta.fromJson(Map<String, dynamic> j) => PuntosCuenta(
        estado: EstadoPuntos.values.asNameMap()[j['estado']] ?? EstadoPuntos.usado,
        menuCodigo: '${j['menuCodigo'] ?? ''}',
        menuSlug: '${j['menuSlug'] ?? ''}',
        negocio: textoONulo(j['negocio']) ?? '',
        mesa: textoONulo(j['mesa']) ?? '',
        logoUrl: textoONulo(j['logoUrl']),
        pagada: j['pagada'] == true,
        pedido: [
          for (final l in (j['pedido'] as List? ?? const []).whereType<Map>())
            (cantidad: toNum(l['cantidad']).toInt(), nombre: '${l['nombre'] ?? ''}', total: toNum(l['total'])),
        ],
        valor: toNum(j['valor']),
      );
}
