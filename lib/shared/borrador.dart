import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';

import '../services/borradores.dart';
import 'avisos.dart';

/// Conserva lo que se va escribiendo en un formulario (ver [Borradores]) y lo devuelve al abrirlo otra vez. Solo guarda
/// los campos que cambiaron, así lo demás sigue siendo lo que diga el servidor. Contraseñas y códigos no van aquí.
class Borrador with WidgetsBindingObserver {
  Borrador({
    required this.clave,
    this.textos = const {},
    Map<String, dynamic> Function()? otros,
    this.aplicar,
    this.escuchar = const [],
    this.alRecuperar,
  }) : _otros = otros {
    _inicial = _leer();
    _actual = _inicial;
    for (final l in _fuentes) {
      l.addListener(cambio);
    }
    WidgetsBinding.instance.addObserver(this);
    _recuperar();
  }

  static const _espera = Duration(milliseconds: 500);

  final String clave;

  /// Los campos de texto, por nombre: se leen y se devuelven solos.
  final Map<String, TextEditingController> textos;

  /// Lo que no es texto (categoría, foto, interruptores…): cómo leerlo y, en [aplicar], cómo devolverlo.
  final Map<String, dynamic> Function()? _otros;
  final void Function(Map<String, dynamic> datos)? aplicar;
  final List<Listenable> escuchar;
  final void Function(VoidCallback descartar)? alRecuperar;

  late Map<String, String> _inicial;
  late Map<String, String> _actual;
  Timer? _pendiente;
  bool _cerrado = false;

  Iterable<Listenable> get _fuentes => [...textos.values, ...escuchar];

  // cada campo en JSON, para compararlo y guardarlo igual sea texto, lista o mapa
  Map<String, String> _leer() => {
    for (final e in textos.entries) e.key: jsonEncode(e.value.text),
    for (final e in (_otros?.call() ?? const <String, dynamic>{}).entries) e.key: jsonEncode(e.value),
  };

  Map<String, dynamic> get _cambios => {
    for (final e in _actual.entries)
      if (_inicial[e.key] != e.value) e.key: jsonDecode(e.value),
  };

  void cambio() {
    if (_cerrado) return;
    final ahora = _leer();
    if (ahora.entries.every((e) => _actual[e.key] == e.value)) return;
    _actual = ahora;
    _pendiente?.cancel();
    _pendiente = Timer(_espera, _escribir);
  }

  void _escribir() {
    _pendiente?.cancel();
    _pendiente = null;
    final datos = _cambios;
    datos.isEmpty ? Borradores.borrar(clave) : Borradores.guardar(clave, datos);
  }

  Future<void> _recuperar() async {
    final datos = await Borradores.leer(clave);
    // si ya empezó a escribir, manda lo nuevo
    if (datos == null || _cerrado || _cambios.isNotEmpty) return;
    _poner(datos);
    if (_cambios.isNotEmpty) alRecuperar?.call(descartar);
  }

  void _poner(Map<String, dynamic> datos) {
    for (final e in textos.entries) {
      if (datos[e.key] case final String texto) e.value.text = texto;
    }
    aplicar?.call(datos);
    cambio();
  }

  /// Vuelve a como estaba el formulario al abrirlo.
  void descartar() {
    if (_cerrado) return;
    _poner({for (final e in _inicial.entries) e.key: jsonDecode(e.value)});
    _escribir();
  }

  /// Se guardó en el servidor: ya no hay nada que conservar. [campos]: solo esos, si el formulario se guarda por partes.
  void guardado([Iterable<String>? campos]) {
    if (_cerrado) {
      // terminó de guardar con el formulario ya cerrado: lo que quedó escrito al cerrarlo sobra
      if (campos == null) Borradores.borrar(clave);
      return;
    }
    _actual = _leer();
    _inicial = {
      ..._inicial,
      for (final e in _actual.entries)
        if (campos == null || campos.contains(e.key)) e.key: e.value,
    };
    _escribir();
  }

  // una llamada, otra app o el botón de recientes: se escribe ya, porque el teléfono puede cerrar la app sin avisar
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _pendiente != null) _escribir();
  }

  void dispose() {
    if (_pendiente != null) _escribir();
    _cerrado = true;
    WidgetsBinding.instance.removeObserver(this);
    for (final l in _fuentes) {
      l.removeListener(cambio);
    }
  }
}

/// Un formulario con [Borrador]: basta con decir su clave y sus campos. Lo que cambie con setState también se conserva.
mixin ConBorrador<T extends StatefulWidget> on State<T> {
  Borrador? _borrador;

  /// Única por formulario y por lo que se edita (menú, producto…). Null: no se conserva.
  String? get claveBorrador;
  Map<String, TextEditingController> get textosBorrador => const {};
  Map<String, dynamic> otrosBorrador() => const {};
  void aplicarBorrador(Map<String, dynamic> datos) {}
  List<Listenable> get escucharBorrador => const [];

  @override
  void initState() {
    super.initState();
    // tras el primer cuadro: para entonces el formulario ya terminó de preparar sus campos
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final clave = claveBorrador;
      if (!mounted || clave == null) return;
      _borrador = Borrador(
        clave: clave,
        textos: textosBorrador,
        otros: otrosBorrador,
        aplicar: (datos) {
          if (mounted) super.setState(() => aplicarBorrador(datos));
        },
        escuchar: escucharBorrador,
        alRecuperar: (descartar) {
          if (mounted) avisarBorrador(context, descartar);
        },
      );
    });
  }

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    _borrador?.cambio();
  }

  void borradorGuardado([Iterable<String>? campos]) => _borrador?.guardado(campos);

  @override
  void dispose() {
    _borrador?.dispose();
    super.dispose();
  }
}

void avisarBorrador(BuildContext context, VoidCallback descartar) => avisar(
  context,
  'Recuperamos lo que habías escrito.',
  accion: (texto: 'Descartar', alTocar: descartar),
);

/// Una foto elegida que quedó en un borrador; null si el teléfono ya borró ese archivo.
File? fotoDeBorrador(Object? ruta) => ruta is String && File(ruta).existsSync() ? File(ruta) : null;
