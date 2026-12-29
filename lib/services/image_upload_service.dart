import 'dart:io';

import 'package:http/http.dart' as http;

import 'api.dart';
import 'api_client.dart';

class ImageUploadService {
  ImageUploadService._();

  static const allowedExtensions = ['jpg', 'jpeg', 'png', 'webp', 'gif'];
  static const maxSizeMb = 5;

  /// Devuelve un mensaje de error o null si el archivo sirve.
  static String? validate(File file) {
    final name = file.path.toLowerCase();
    final dot = name.lastIndexOf('.');
    final ext = dot >= 0 ? name.substring(dot + 1) : '';
    if (!allowedExtensions.contains(ext)) {
      return 'Solo se permiten imágenes JPG, PNG, WebP o GIF.';
    }
    if (file.lengthSync() > maxSizeMb * 1024 * 1024) {
      return 'La imagen no puede superar $maxSizeMb MB.';
    }
    return null;
  }

  static Future<String> upload(File file, String folder) async {
    final data = await ApiClient.instance.enviarFormulario(
      'POST',
      '/api/v1/images/upload',
      query: {'folder': folder},
      archivo: file,
    );
    final url = data is Map ? data['url'] as String? : null;
    if (url == null || url.isEmpty) {
      throw const ApiException('El servidor no devolvió la URL de la imagen.');
    }
    return url;
  }

  /// Guarda algo que lleva imágenes: sube las nuevas y llama a guardar con las urls, en el mismo orden. Si una no sube o
  /// el servidor rechaza el guardado, borra las que se acababan de subir. Con un corte de conexión o un fallo del
  /// servidor al guardar no las borra: pudo haberse guardado. Cada imagen trae su url (ya guardada) o su archivo.
  static Future<void> guardarCon(
    List<({String? url, File? archivo})> imagenes,
    String carpeta,
    Future<void> Function(List<String> urls) guardar,
  ) async {
    final nuevas = <String>[];
    Future<void> borrarNuevas() => Future.wait(nuevas.map(delete));

    final urls = <String>[];
    try {
      for (final i in imagenes) {
        final archivo = i.archivo;
        if (archivo != null) nuevas.add(await upload(archivo, carpeta));
        urls.add(archivo != null ? nuevas.last : i.url!);
      }
    } catch (_) {
      await borrarNuevas();
      rethrow;
    }
    try {
      await guardar(urls);
    } on ApiException catch (e) {
      if (e.status case final s? when s >= 400 && s < 500) await borrarNuevas();
      rethrow;
    }
  }

  /// Lo mismo con una sola imagen nueva.
  static Future<void> guardarConUna(File archivo, String carpeta, Future<void> Function(String url) guardar) =>
      guardarCon([(url: null, archivo: archivo)], carpeta, (urls) => guardar(urls.first));

  static Future<void> delete(String url) async {
    try {
      final token = ApiClient.instance.token;
      if (token == null) return;
      final uri = Uri.parse(
        '$kApiBase/api/v1/images',
      ).replace(queryParameters: {'url': url});
      await http
          .delete(uri, headers: {'Authorization': 'Bearer $token'})
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      // Rollback best-effort: no debe impedir que el menú siga utilizable.
    }
  }
}
