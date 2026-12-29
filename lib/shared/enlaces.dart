// Las direcciones de la web que se comparten o van en un QR (equivale a utils/rutaMenu.js).

const kWebBase = 'https://app.zammpy.com';

String enlaceMenu(String slug) => '$kWebBase/$slug';

/// La dirección que lleva el QR impreso de una mesa.
String enlaceMesa(String qr) => '$kWebBase/mesa/$qr';

/// El QR que se le muestra al cliente para que sume los puntos de su pedido.
String enlacePuntos(String cuenta) => '$kWebBase/puntos/$cuenta';
