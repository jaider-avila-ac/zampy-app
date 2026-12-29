// Las direcciones de la web que se comparten o van en un QR (equivale a utils/rutaMenu.js).

const kWebBase = 'https://app.zammpy.com';

String enlaceMenu(String slug) => '$kWebBase/$slug';

/// La dirección que lleva el QR impreso de una mesa.
String enlaceMesa(String qr) => '$kWebBase/mesa/$qr';

/// El QR que se le muestra al cliente para que sume los puntos de su pedido.
String enlacePuntos(String cuenta) => '$kWebBase/puntos/$cuenta';

// Rutas propias de la app de un solo segmento (nunca son el slug de un menú).
const _rutasReservadas = {
  'menus', 'perfil', 'settings', 'notifications', 'logros', 'pedidos', 'mesa', 'puntos',
  'invitaciones', 'suscripcion', 'login', 'register', 'explore', 'about',
  'menu', 'auth', 'invite', 'billing', 'mesero', 'cocina', 'repartidor', 'preview',
};

/// Un menú vive en `/slug` (un solo segmento que no es una ruta reservada), como en React.
bool esSlugDeMenu(String path) {
  final segs = path.split('/').where((s) => s.isNotEmpty).toList();
  return segs.length == 1 && !_rutasReservadas.contains(segs.first);
}

/// A dónde lleva un QR de Zammpy dentro de la app: un menú, una mesa o los puntos de un pedido. Null si no es de Zammpy.
String? rutaDeQr(String texto) {
  final uri = Uri.tryParse(texto.trim());
  if (uri == null || !const {'zammpy.com', 'www.zammpy.com', 'app.zammpy.com'}.contains(uri.host.toLowerCase())) return null;
  final segs = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  if (segs.length == 1 && esSlugDeMenu(uri.path)) return '/menu/${segs.single}';
  // los QR viejos de un menú son /menu/<slug>
  if (segs.length == 2 && const {'menu', 'mesa', 'puntos'}.contains(segs.first)) return '/${segs.join('/')}';
  return null;
}
