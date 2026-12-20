import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import 'api_client.dart';
import 'suscripcion_service.dart';

/// El precio que se muestra en la pantalla de pago, o null si Google Play todavía no tiene el de hoy:
/// en pesos debe ser exactamente el que calculó Zammpy; en otra moneda se muestra el de Google.
String? precioEnTienda(Map<String, dynamic> cobro, ProductDetails producto) {
  if (producto.currencyCode != 'COP') return producto.price;
  final igual = (producto.rawPrice * 100).round() == cobro['montoCentavos'];
  return igual ? producto.price : null;
}

/// Compras con Google Play. La app solo compra y avisa al servidor: es él quien comprueba la compra
/// con Google y activa el menú.
class GooglePlayService {
  GooglePlayService._();

  static const _compraAnterior =
      'Google Play todavía está terminando una compra anterior. Espera un momento y vuelve a intentarlo.';

  static StreamSubscription<List<PurchaseDetails>>? _compras;
  static String? _producto;
  static Completer<Map<String, dynamic>?>? _enCurso;

  static bool get disponible =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Con sesión iniciada: atiende las compras y vuelve a enviar las que quedaron sin confirmar
  /// (se cerró la app, no había internet o se pagó en efectivo).
  static Future<void> escuchar() async {
    if (!disponible) return;
    _compras ??= InAppPurchase.instance.purchaseStream.listen(
      (compras) => compras.forEach(_atender),
    );
    try {
      await InAppPurchase.instance.restorePurchases();
    } catch (e) {
      debugPrint('[GooglePlay] No se revisaron las compras pendientes: $e');
    }
  }

  static void detener() {
    _compras?.cancel();
    _compras = null;
  }

  /// El producto con su precio; null si Google Play no lo tiene (todavía no llega un precio nuevo).
  static Future<ProductDetails?> producto(String id) async {
    if (!await InAppPurchase.instance.isAvailable()) {
      throw Exception('No se pudo conectar con Google Play. Revisa que hayas iniciado sesión en Play Store.');
    }
    final r = await InAppPurchase.instance.queryProductDetails({id});
    return r.productDetails.firstOrNull;
  }

  /// Compra un mes para el pago con esa referencia. Devuelve { status, mensaje }; null si la persona cancela.
  static Future<Map<String, dynamic>?> comprar(
    ProductDetails producto,
    String referencia,
  ) async {
    final enCurso = Completer<Map<String, dynamic>?>();
    _producto = producto.id;
    _enCurso = enCurso;
    final abierta = await InAppPurchase.instance.buyConsumable(
      purchaseParam: PurchaseParam(
        productDetails: producto,
        applicationUserName: referencia,
      ),
      autoConsume: false, // la consume el servidor al activar el menú
    );
    if (!abierta) {
      _enCurso = null;
      unawaited(escuchar());
      throw Exception(_compraAnterior);
    }
    return enCurso.future;
  }

  static Future<void> _atender(PurchaseDetails compra) async {
    if (compra.status == PurchaseStatus.canceled) return _terminar(null);
    final token = compra.verificationData.serverVerificationData;
    if (compra.status == PurchaseStatus.error || token.isEmpty) {
      final yaComprado = compra.error?.message.contains('itemAlreadyOwned') ?? false;
      if (yaComprado) unawaited(escuchar());
      return _terminar({
        'status': 'DECLINED',
        'mensaje': yaComprado ? _compraAnterior : 'Google Play no pudo completar el pago. No se te cobró.',
      });
    }

    final resultado = await _confirmar(token);
    if (const ['APPROVED', 'REFUND_PENDING'].contains(resultado['status'])) {
      await _olvidar(compra);
    }
    if (compra.productID == _producto) _terminar(resultado);
  }

  static Future<Map<String, dynamic>> _confirmar(String token) async {
    try {
      return await SuscripcionService.confirmarGooglePlay(token);
    } catch (e) {
      final rechazada = e is ApiException && e.status != null && e.status! >= 400 && e.status! < 500 && e.status != 401;
      return rechazada
          ? {'status': 'DECLINED', 'mensaje': e.toString()}
          : {
              'status': 'PENDING',
              'mensaje': 'Google recibió tu pago, pero aún no pudimos confirmarlo. Lo haremos automáticamente; no lo repitas.',
            };
    }
  }

  /// El servidor ya la consumió: así el teléfono también lo sabe y deja comprar el mismo plan para otro menú.
  static Future<void> _olvidar(PurchaseDetails compra) async {
    try {
      await InAppPurchase.instance
          .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>()
          .consumePurchase(compra);
    } catch (e) {
      debugPrint('[GooglePlay] La compra ya estaba consumida: $e');
    }
  }

  static void _terminar(Map<String, dynamic>? resultado) {
    _enCurso?.complete(resultado);
    _enCurso = null;
  }
}
