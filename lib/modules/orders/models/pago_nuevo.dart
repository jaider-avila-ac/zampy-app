/// Un pago (o devolución) por registrar en una cuenta de mesa. El requestId evita duplicarlo si se reintenta.
class PagoNuevo {
  const PagoNuevo({required this.requestId, required this.devolucion, required this.medio, required this.valor, this.motivo});

  final String requestId;
  final bool devolucion;
  final String medio;
  final num valor;
  final String? motivo;

  Map<String, dynamic> toJson() => {
        'requestId': requestId,
        'tipo': devolucion ? 'REVERSO' : 'ABONO',
        'medio': medio,
        'valor': valor,
        'motivo': ?motivo,
      };
}
