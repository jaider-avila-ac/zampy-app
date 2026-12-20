import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:zammpy_app/modules/subscription/components/auto_charge_section.dart';
import 'package:zammpy_app/services/google_play_service.dart';

ProductDetails _producto(String moneda, double valor, String precio) => ProductDetails(
  id: 'mes_basico_699',
  title: '',
  description: '',
  price: precio,
  rawPrice: valor,
  currencyCode: moneda,
);

void main() {
  const cobro = {'montoCentavos': 2408537, 'productoGoogle': 'mes_basico_699'};

  test('en pesos solo se vende si Google cobra exactamente lo que calculó Zammpy', () {
    expect(precioEnTienda(cobro, _producto('COP', 24085.37, r'$ 24.085,37')), r'$ 24.085,37');
    expect(precioEnTienda(cobro, _producto('COP', 24085, r'$ 24.085')), isNull);
    expect(precioEnTienda(cobro, _producto('COP', 23900.10, r'$ 23.900,10')), isNull);
  });

  test('en otra moneda se muestra el precio de Google', () {
    expect(precioEnTienda(cobro, _producto('MXN', 139, r'$139.00')), r'$139.00');
  });

  test('el cobro automático solo aparece si hay una tarjeta guardada en la web', () {
    final sus = {'tipoPlan': 'basico', 'estado': 'ACTIVE'};
    expect(AutoChargeSection.aplica(sus), isFalse);
    expect(AutoChargeSection.aplica({...sus, 'tieneTarjetaGuardada': true}), isTrue);
  });
}
