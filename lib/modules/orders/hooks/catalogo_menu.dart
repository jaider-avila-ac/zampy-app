import '../../../services/api_client.dart';
import '../../menu/public/models/public_menu_model.dart';

/// Los productos y grupos PUBLICADOS del menú, para saber qué se le puede agregar a cada plato. Null si el menú no
/// está publicado o no se pudo leer: solo no se ofrecen adiciones, lo demás sigue igual.
Future<PublicMenuData?> cargarCatalogo(String slug) async {
  try {
    final data = await ApiClient.instance.get('/api/v1/public/menu/$slug', auth: false);
    if (data is! Map || data['published'] is! Map) return null;
    return PublicMenuData.fromRoot(Map<String, dynamic>.from(data));
  } catch (_) {
    return null;
  }
}
