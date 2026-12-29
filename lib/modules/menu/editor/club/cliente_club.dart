import '../../../club/models/club.dart' show numero;
import '../../../orders/models/pedido_negocio.dart' show textoONulo, toNum;

/// Un cliente del club, para el dueño. [telefono]: solo llega si aceptó promociones.
class ClienteClub {
  const ClienteClub({
    required this.codigo,
    required this.nombre,
    this.puntos = 0,
    this.compras = 0,
    this.ultimaCompra,
    this.aceptaPromos = false,
    this.telefono,
  });

  final String codigo;
  final String nombre;
  final int puntos;
  final int compras;
  final DateTime? ultimaCompra;
  final bool aceptaPromos;
  final String? telefono;

  int? diasSinVenir([DateTime? ahora]) {
    final ultima = ultimaCompra;
    return ultima == null ? null : (ahora ?? DateTime.now()).difference(ultima).inDays;
  }

  /// Compraba y lleva más de un mes sin volver.
  bool seFue([DateTime? ahora]) {
    final ultima = ultimaCompra;
    return ultima != null && (ahora ?? DateTime.now()).difference(ultima) > const Duration(days: 30);
  }

  /// "3 compras · última hace 2 días"
  String resumen([DateTime? ahora]) {
    if (compras == 0) return 'Aún no ha comprado';
    final dias = diasSinVenir(ahora) ?? 0;
    final cuando = dias <= 0 ? 'hoy' : (dias == 1 ? 'ayer' : 'hace $dias días');
    return '$compras ${compras == 1 ? 'compra' : 'compras'} · última $cuando';
  }

  /// El mensaje de WhatsApp ya escrito; null si no se le puede escribir.
  Uri? whatsapp(String negocio) {
    final tel = telefono;
    if (tel == null) return null;
    final tiene = puntos > 0 ? 'Tienes ${numero(puntos)} puntos para cambiar por premios. ' : '';
    final texto = 'Hola ${nombre.split(' ').first}, te escribimos de $negocio. $tiene¡Te esperamos!';
    return Uri.parse('https://wa.me/${tel.replaceAll(RegExp(r'\D'), '')}?text=${Uri.encodeComponent(texto)}');
  }

  factory ClienteClub.fromJson(Map<String, dynamic> j) => ClienteClub(
        codigo: '${j['codigo'] ?? ''}',
        nombre: textoONulo(j['nombre']) ?? 'Cliente',
        puntos: toNum(j['puntos']).toInt(),
        compras: toNum(j['compras']).toInt(),
        ultimaCompra: DateTime.tryParse('${j['ultimaCompra'] ?? ''}'),
        aceptaPromos: j['aceptaPromos'] == true,
        telefono: textoONulo(j['telefono']),
      );
}

/// Una compra que le dio puntos. [mesa] null: fue un domicilio.
class CompraClub {
  const CompraClub({required this.codigo, this.mesa, this.fecha, required this.puntos, this.anulada = false});

  final String codigo;
  final String? mesa;
  final DateTime? fecha;
  final int puntos;
  final bool anulada;

  factory CompraClub.fromJson(Map<String, dynamic> j) => CompraClub(
        codigo: '${j['codigo'] ?? ''}',
        mesa: textoONulo(j['mesa']),
        fecha: DateTime.tryParse('${j['fecha'] ?? ''}'),
        puntos: toNum(j['puntos']).toInt(),
        anulada: j['anulada'] == true,
      );
}
