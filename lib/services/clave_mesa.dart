import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const _storage = FlutterSecureStorage(aOptions: AndroidOptions(encryptedSharedPreferences: true));

/// La clave con la que el servidor reconoce a este celular en una mesa cuando no hay sesión. En el navegador es una
/// galleta que se maneja sola; aquí se guarda cifrada y se envía en cada petición hasta que vence.
class ClaveMesa {
  ClaveMesa._();

  static const _llave = 'mesa';
  static String? _clave;
  static DateTime _vence = DateTime(0);
  static bool _leida = false;

  static Future<Map<String, String>> encabezados() async {
    if (!_leida) {
      _leida = true;
      final partes = (await _storage.read(key: _llave).catchError((_) => null))?.split('|') ?? const [];
      if (partes.length == 2) {
        _clave = partes[0];
        _vence = DateTime.tryParse(partes[1]) ?? DateTime(0);
      }
    }
    final clave = _clave;
    return clave == null || DateTime.now().isAfter(_vence) ? const {} : {'Cookie': 'zammpy_mesa=$clave'};
  }

  /// Guarda la clave si la respuesta trae una nueva.
  static Future<void> recibir(Map<String, String> encabezados) async {
    final nueva = leer(encabezados['set-cookie']);
    if (nueva == null) return;
    _clave = nueva.clave;
    _vence = DateTime.now().add(nueva.dura);
    _leida = true;
    await _storage.write(key: _llave, value: '$_clave|${_vence.toIso8601String()}').catchError((_) {});
  }

  static ({String clave, Duration dura})? leer(String? galleta) {
    final clave = RegExp(r'zammpy_mesa=([^;,\s]+)').firstMatch(galleta ?? '')?.group(1);
    if (clave == null) return null;
    final segundos = int.tryParse(RegExp(r'max-age=(\d+)', caseSensitive: false).firstMatch(galleta!)?.group(1) ?? '') ?? 0;
    return (clave: clave, dura: Duration(seconds: segundos));
  }
}
