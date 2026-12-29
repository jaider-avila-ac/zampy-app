import '../../../shared/confirmar_dialog.dart';

/// Cómo termina un domicilio: sale de la cocina, pasa al historial y ya no cambia. Por eso se confirma antes.
const finales = <String, Confirmacion>{
  'entregado': Confirmacion(
      '¿Ya se entregó el pedido?', 'Sale de la cocina y queda en el historial.', 'Sí, entregado'),
  'cancelado': Confirmacion('¿Cancelar este pedido?',
      'Se le avisa al cliente y queda en el historial como cancelado. No se puede deshacer.', 'Sí, cancelar',
      peligro: true),
};
