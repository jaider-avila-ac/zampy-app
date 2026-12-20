import 'editor_models.dart';

// Equivalente a los requisitos de usePublish.js + RequirementsBlock.jsx en React; los mismos que exige el backend
// (MenuPublicacionServiceImpl).

bool _hay(String? v) => (v ?? '').trim().isNotEmpty;

/// Lo que le falta al menú para poder publicarse; vacío si ya se puede.
List<String> requisitosFaltantes(LiveMenu menu, {bool slugOcupado = false}) {
  final info = menu.info;
  return [
    if (slugOcupado)
      'El dominio /${menu.slug} ya está publicado por otro negocio. Cámbialo en la información del negocio.',
    if (!_hay(info.logoUrl)) 'Sube el logo del negocio.',
    if (!_hay(info.bannerUrl)) 'Sube la portada del menú.',
    if (![info.phone, info.whatsapp, info.email].any(_hay))
      'Agrega al menos un teléfono, WhatsApp o correo comercial.',
    if (!_hay(info.municipioCodigo) || !_hay(info.address))
      'Agrega la ubicación del local (municipio y dirección).',
    if (menu.categories.isEmpty) 'Agrega al menos una categoría.',
    if (menu.products.isEmpty) 'Agrega al menos un producto.',
    // la foto no es obligatoria (el menú muestra el logo como respaldo): solo falta algo si no hay precio
    for (final p in menu.products.where((p) => p.price <= 0).take(6)) 'Ponle precio a "${p.name}".',
  ];
}
