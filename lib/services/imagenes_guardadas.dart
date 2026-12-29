import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:path_provider/path_provider.dart';

/// Lo que la app guarda de las fotos, siempre con tope: así abrir cientos de menús no llena el teléfono ni su memoria.
/// Todo va en la carpeta temporal, que Android también puede vaciar si le falta espacio.
abstract final class ImagenesGuardadas {
  static const _carpeta = 'imagenesZammpy';
  static const _maxFotos = 300; // al pasarse, se borran las que llevan más tiempo sin verse
  static const _maxDisco = 60 << 20; // 60 MB, por si alguna no viene reducida
  static const _maxMemoria = 60 << 20;

  static final gestor = CacheManager(Config(
    _carpeta,
    stalePeriod: const Duration(days: 14),
    maxNrOfCacheObjects: _maxFotos,
    fileService: HttpFileService()..concurrentFetches = 4,
  ));

  /// Al abrir la app: pone el tope de memoria y limpia lo que sobra, sin hacer esperar a nadie.
  static void iniciar() {
    PaintingBinding.instance.imageCache
      ..maximumSizeBytes = _maxMemoria
      ..maximumSize = 200;
    if (!kIsWeb) _limpiar().catchError((_) {}); // es solo limpieza: si falla, se intenta al volver a abrir
  }

  static Future<void> _limpiar() async {
    final temporal = await getTemporaryDirectory();
    final fotos = Directory('${temporal.path}/$_carpeta');
    if (await fotos.exists() && await pesoDe(fotos) > _maxDisco) await gestor.emptyCache();
    await borrarSobrantes(temporal, conservar: _carpeta);
  }

  @visibleForTesting
  static Future<int> pesoDe(Directory carpeta) async {
    var total = 0;
    await for (final f in carpeta.list(recursive: true)) {
      if (f is File) total += await f.length();
    }
    return total;
  }

  static final _deUnSoloUso = RegExp(r'\.(jpe?g|png|webp|gif|heic|pdf)$', caseSensitive: false);

  /// Las copias que deja el selector de fotos (y los PDF compartidos) de hace más de un día: nadie más las borra.
  @visibleForTesting
  static Future<void> borrarSobrantes(Directory temporal, {required String conservar, DateTime? ahora}) async {
    final limite = (ahora ?? DateTime.now()).subtract(const Duration(days: 1));
    Future<bool> sobra(FileSystemEntity f) async =>
        f is File && _deUnSoloUso.hasMatch(f.path) && (await f.lastModified()).isBefore(limite);

    await for (final e in temporal.list()) {
      if (e is File) {
        if (await sobra(e)) await e.delete();
      } else if (e is Directory && !e.path.endsWith(conservar)) {
        final dentro = await e.list().toList();
        if (dentro.isEmpty) continue;
        if ((await Future.wait(dentro.map(sobra))).every((s) => s)) await e.delete(recursive: true);
      }
    }
  }
}
