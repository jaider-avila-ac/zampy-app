import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Lo escrito en un formulario sin guardar. Se queda solo en este teléfono, cifrado: nunca se envía al servidor. Vence
/// en un día y se borra al guardar el formulario o al cerrar sesión.
class Borradores {
  Borradores._();

  static const _storage = FlutterSecureStorage(aOptions: AndroidOptions(encryptedSharedPreferences: true));
  static const _prefijo = 'borrador:';
  static const vigencia = Duration(days: 1);

  static Future<Map<String, dynamic>?> leer(String clave) async {
    try {
      final guardado = await _storage.read(key: '$_prefijo$clave');
      if (guardado == null) return null;
      final sobre = jsonDecode(guardado) as Map<String, dynamic>;
      if (DateTime.now().difference(DateTime.parse(sobre['en'] as String)) < vigencia) {
        return sobre['datos'] as Map<String, dynamic>;
      }
      await borrar(clave);
    } catch (_) {
      // sin almacenamiento o dañado: el formulario abre como siempre
    }
    return null;
  }

  static Future<void> guardar(String clave, Map<String, dynamic> datos) => _sinFallar(
    () => _storage.write(
      key: '$_prefijo$clave',
      value: jsonEncode({'en': DateTime.now().toIso8601String(), 'datos': datos}),
    ),
  );

  static Future<void> borrar(String clave) => _sinFallar(() => _storage.delete(key: '$_prefijo$clave'));

  /// Al cerrar sesión: quien entre después en este teléfono no ve lo que otro dejó escrito.
  static Future<void> borrarTodos() => _sinFallar(() async {
    final claves = (await _storage.readAll()).keys.where((c) => c.startsWith(_prefijo));
    for (final c in claves) {
      await _storage.delete(key: c);
    }
  });

  // no poder guardar el borrador no puede estorbar a quien está escribiendo
  static Future<void> _sinFallar(Future<void> Function() accion) async {
    try {
      await accion();
    } catch (_) {}
  }
}
