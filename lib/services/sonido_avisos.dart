import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// El sonido cuando llega un pedido o un aviso: encendido salvo que lo apaguen en Ajustes. Vale para este dispositivo
/// (la tablet de la cocina puede sonar y el celular del dueño no). Equivale a useSonidoAvisos.js.
/// Para cambiarlo basta con reemplazar assets/sonidos/notificacion.wav por otro audio con el mismo nombre.
class SonidoAvisos {
  SonidoAvisos._();

  static const _storage = FlutterSecureStorage(aOptions: AndroidOptions(encryptedSharedPreferences: true));
  static const _clave = 'sonido_avisos';

  static AudioPlayer? _reproductor;
  static bool _activo = true;

  static bool get activo => _activo;

  /// Al arrancar: lee la preferencia guardada.
  static Future<void> init() async {
    try {
      _activo = (await _storage.read(key: _clave)) != 'no';
    } catch (_) {
      // sin almacenamiento: queda encendido
    }
  }

  /// Al encenderlo suena una vez, para probarlo.
  static Future<void> cambiar(bool activo) async {
    _activo = activo;
    if (activo) await sonar();
    try {
      await _storage.write(key: _clave, value: activo ? 'si' : 'no');
    } catch (_) {
      // sin almacenamiento: vale hasta cerrar la app
    }
  }

  static Future<void> sonar() async {
    if (!_activo) return;
    try {
      final r = _reproductor ??= await _crear();
      await r.stop(); // si llegan varios avisos seguidos, empieza de nuevo
      await r.play(AssetSource('sonidos/notificacion.wav'));
    } catch (_) {
      // este dispositivo no tiene audio
    }
  }

  /// Suena sin cortar la música que tenga puesta el negocio.
  static Future<AudioPlayer> _crear() async {
    final r = AudioPlayer();
    await r.setAudioContext(AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build());
    return r;
  }
}
