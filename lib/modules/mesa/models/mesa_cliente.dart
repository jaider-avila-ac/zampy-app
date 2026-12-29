import '../../orders/models/cuenta_mesa.dart';
import '../../orders/models/pedido_negocio.dart' show textoONulo, toNum;

/// En qué va este celular con la mesa del enlace.
enum EstadoMesa { bloqueada, disponible, completa, dentro, retirado }

/// La mesa como la ve el cliente. [menuSlug] y [miNombre] solo llegan a quien ya está dentro.
class MesaCliente {
  const MesaCliente({
    required this.estado,
    required this.negocio,
    required this.mesa,
    this.logoUrl,
    this.menuSlug = '',
    this.miNombre = '',
    this.invitado = false,
  });

  final EstadoMesa estado;
  final String negocio;
  final String mesa;
  final String? logoUrl;
  final String menuSlug;
  final String miNombre;
  final bool invitado; // está dentro sin cuenta de Zammpy

  bool get dentro => estado == EstadoMesa.dentro;

  factory MesaCliente.fromJson(Map<String, dynamic> j) => MesaCliente(
        estado: EstadoMesa.values.asNameMap()[j['estado']] ?? EstadoMesa.bloqueada,
        negocio: textoONulo(j['negocio']) ?? '',
        mesa: textoONulo(j['mesa']) ?? '',
        logoUrl: textoONulo(j['logoUrl']),
        menuSlug: textoONulo(j['menuSlug']) ?? '',
        miNombre: textoONulo(j['miNombre']) ?? '',
        invitado: j['invitado'] == true,
      );
}

/// Un pedido de la mesa. [mio]: lo hizo este celular; solo ese se puede cancelar, hasta [cancelableHasta].
class PedidoMesa {
  const PedidoMesa({required this.ronda, required this.mio, required this.cancelableHasta});

  final RondaCuenta ronda;
  final bool mio;
  final DateTime cancelableHasta;

  bool get cancelado => ronda.estado == 'cancelado';

  /// A lo que pidió otra persona no se le agrega nada; a lo que anotó el mesero, sí.
  bool get admiteAdiciones => !cancelado && (mio || ronda.persona == null);

  factory PedidoMesa.fromJson(Map<String, dynamic> j) => PedidoMesa(
        ronda: RondaCuenta.fromJson(j),
        mio: j['mio'] == true,
        // los segundos corren desde que llegó la respuesta, no desde que se dibuja la tarjeta
        cancelableHasta: DateTime.now().add(Duration(seconds: toNum(j['segundosParaCancelar']).toInt())),
      );
}

/// La cuenta de toda la mesa.
class CuentaCliente {
  const CuentaCliente({required this.mesa, this.total = 0, this.pagado = 0, this.saldo = 0, this.pedidos = const []});

  final String mesa;
  final num total;
  final num pagado;
  final num saldo;
  final List<PedidoMesa> pedidos;

  static num _suma(Iterable<PedidoMesa> l) => l.fold<num>(0, (t, p) => t + p.ronda.total);

  Iterable<PedidoMesa> get _vigentes => pedidos.where((p) => !p.cancelado);

  /// Lo que pidió este celular; 0 si no pidió nada o si todo es suyo (ya lo dice el total).
  num get mio => _vigentes.any((p) => !p.mio) ? _suma(_vigentes.where((p) => p.mio)) : 0;

  /// Lo que el restaurante le corrigió a la cuenta.
  num get correccion => total - _suma(_vigentes);

  /// Los que se muestran, lo más reciente primero: lo cancelado por otros no se ve.
  List<PedidoMesa> get visibles => pedidos.where((p) => p.mio || !p.cancelado).toList().reversed.toList();

  factory CuentaCliente.fromJson(Map<String, dynamic> j) => CuentaCliente(
        mesa: textoONulo(j['mesa']) ?? '',
        total: toNum(j['total']),
        pagado: toNum(j['pagado']),
        saldo: toNum(j['saldo']),
        pedidos: [
          for (final p in (j['pedidos'] as List? ?? const []).whereType<Map>()) PedidoMesa.fromJson(Map<String, dynamic>.from(p)),
        ],
      );
}
