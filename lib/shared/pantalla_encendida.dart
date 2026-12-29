import 'package:wakelock_plus/wakelock_plus.dart';

/// Mientras esté encendida, la pantalla del equipo no se apaga sola (equivale a usePantallaEncendida.js).
Future<void> pantallaEncendida(bool encendida) async {
  try {
    await WakelockPlus.toggle(enable: encendida);
  } catch (_) {
    // el equipo no lo permite: se apaga como siempre
  }
}
