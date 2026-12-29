import '../../orders/models/pedido_negocio.dart' show textoONulo, toNum;
import '../../orders/utils/formato.dart';

/// 1.200 (sin signo de pesos).
String numero(num n) => precio(n).replaceFirst(r'$', '');

String textoPuntos(num n) => '${numero(n)} ${n == 1 ? 'punto' : 'puntos'}';

class Premio {
  const Premio({required this.codigo, required this.nombre, required this.puntos, this.valor = 0});

  final String codigo;
  final String nombre;
  final int puntos;
  final num valor; // lo que le cuesta al dueño; a los clientes no les llega

  factory Premio.fromJson(Map<String, dynamic> j) => Premio(
        codigo: '${j['codigo'] ?? ''}',
        nombre: '${j['nombre'] ?? ''}',
        puntos: toNum(j['puntos']).toInt(),
        valor: toNum(j['valor']),
      );
}

/// Quien ve el club, si ya se unió.
class Socio {
  const Socio({required this.nombre, required this.puntos, this.venceEn, this.aceptaPromos = false, this.tieneTelefono = false});

  final String nombre;
  final int puntos;
  final DateTime? venceEn;
  final bool aceptaPromos;
  final bool tieneTelefono;

  factory Socio.fromJson(Map<String, dynamic> j) => Socio(
        nombre: textoONulo(j['nombre']) ?? '',
        puntos: toNum(j['puntos']).toInt(),
        venceEn: DateTime.tryParse('${j['venceEn'] ?? ''}'),
        aceptaPromos: j['aceptaPromos'] == true,
        tieneTelefono: j['tieneTelefono'] == true,
      );
}

/// El club de puntos de un negocio: lo que configura el dueño y, para un cliente, su participación.
class Club {
  const Club({
    this.activo = false,
    this.pesosPorPunto = 1000,
    this.mesesVigencia = 6,
    this.compraMinima = 0,
    this.premios = const [],
    this.puedeUnirse = false,
    this.socio,
  });

  final bool activo;
  final int pesosPorPunto;
  final int mesesVigencia;
  final int compraMinima;
  final List<Premio> premios; // del más barato al más caro
  final bool puedeUnirse;
  final Socio? socio;

  /// Los que daría una compra. Los definitivos los cuenta el servidor al terminarla.
  int puntosDe(num total) => activo && pesosPorPunto > 0 ? total ~/ pesosPorPunto : 0;

  /// El premio más barato que todavía no le alcanza; null si ya puede pedir cualquiera.
  Premio? get siguiente => premios.where((p) => p.puntos > (socio?.puntos ?? 0)).firstOrNull;

  /// Lo que falta por comprar en este pedido para poder llevar un premio; 0 si ya se puede.
  num faltaPara(num total) => total >= compraMinima ? 0 : compraMinima - total;

  List<Premio> get alcanzados => [
        if (socio case final s?)
          for (final p in premios) if (p.puntos <= s.puntos) p,
      ];

  factory Club.fromJson(Map<String, dynamic> j) => Club(
        activo: j['activo'] == true,
        pesosPorPunto: toNum(j['pesosPorPunto']).toInt(),
        mesesVigencia: toNum(j['mesesVigencia']).toInt(),
        compraMinima: toNum(j['compraMinima']).toInt(),
        premios: [
          for (final p in (j['premios'] as List? ?? const []).whereType<Map>()) Premio.fromJson(Map<String, dynamic>.from(p)),
        ],
        puedeUnirse: j['puedeUnirse'] == true,
        socio: j['socio'] is Map ? Socio.fromJson(Map<String, dynamic>.from(j['socio'] as Map)) : null,
      );
}
