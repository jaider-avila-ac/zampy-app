/// Algo que la persona reportó y qué se decidió; los textos los da el backend.
class MiReporte {
  const MiReporte({required this.menu, required this.motivo, required this.fecha, required this.resultado, required this.pendiente, this.resena});

  final String menu;
  final String? resena; // null: reportó el menú
  final String motivo;
  final String fecha;
  final String resultado;
  final bool pendiente;

  factory MiReporte.fromJson(Map<String, dynamic> j) => MiReporte(
        menu: j['menu'] as String? ?? '',
        resena: j['resena'] as String?,
        motivo: j['motivo'] as String? ?? '',
        fecha: j['fecha'] as String? ?? '',
        resultado: j['resultado'] as String? ?? '',
        pendiente: j['estado'] == 'pendiente',
      );
}
