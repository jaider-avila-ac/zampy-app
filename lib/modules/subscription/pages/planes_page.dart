import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../components/layout/sidebar.dart';
import '../../../shared/app_colors.dart';
import '../../../shared/avisos.dart';
import '../../../shared/responsive.dart';
import '../../orders/components/comun/estados_lista.dart';
import '../components/planes/barra_continuar.dart';
import '../components/planes/cabecera_planes.dart';
import '../components/planes/comparar_planes.dart';
import '../components/planes/tarjeta_plan.dart';
import '../hooks/use_planes.dart';
import '../utils/plan_vista.dart';

// Equivalente a src/modules/subscription/pages/PlanesPage.jsx en React

class PlanesPage extends StatefulWidget {
  const PlanesPage({super.key, required this.menuId});
  final String menuId;

  @override
  State<PlanesPage> createState() => _PlanesPageState();
}

class _PlanesPageState extends State<PlanesPage> {
  late final _ctrl = UsePlanes(widget.menuId);

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    await _ctrl.cargar();
    if (mounted && _ctrl.yaTienePlan) context.go('/menus/${widget.menuId}');
  }

  Future<void> _usarPrueba() async {
    try {
      await _ctrl.usarPrueba();
      if (mounted) context.go('/menus/${widget.menuId}');
    } catch (e) {
      if (mounted) avisar(context, e.toString().replaceFirst('Exception: ', ''), error: true);
    }
  }

  (String, String) get _textos => _ctrl.vencida
      ? (
          'Renueva y sigue como estabas',
          'Tu suscripción venció. Si renuevas ahora conservas tu precio en dólares; si se suspende, pagas el precio de ese día.',
        )
      : (
          'Elige el plan de tu negocio',
          _ctrl.promo ?? 'Pagas mes a mes y solo por este menú. Toca un plan para ver lo que trae.',
        );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _ctrl,
        builder: (context, _) {
          final elegido = _ctrl.elegido;
          final listo = !_ctrl.cargando && !_ctrl.yaTienePlan && _ctrl.error.isEmpty;
          return Scaffold(
            backgroundColor: Colors.white,
            drawer: const AppSidebar(),
            appBar: AppBar(
              backgroundColor: AppColors.kBlue,
              foregroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
              leading: BackButton(
                onPressed: () => context.canPop() ? context.pop() : context.go('/menus/${widget.menuId}'),
              ),
              actions: [
                Builder(
                  builder: (ctx) => IconButton(
                    icon: const Icon(Icons.menu, semanticLabel: 'Abrir menú'),
                    onPressed: () => Scaffold.of(ctx).openDrawer(),
                  ),
                ),
              ],
            ),
            body: listo
                ? _contenido(context)
                : _ctrl.error.isEmpty
                    ? const Center(child: CargandoLista())
                    : ErrorPantalla(_ctrl.error, onReintentar: _cargar),
            bottomNavigationBar: listo && elegido != null
                ? BarraContinuar(
                    plan: elegido,
                    texto: _ctrl.vencida ? 'Renovar' : 'Continuar',
                    onContinuar: () => context.push(_ctrl.rutaDePago),
                  )
                : null,
          );
        },
      );

  Widget _contenido(BuildContext context) {
    final (titulo, texto) = _textos;
    final margen = contenidoPadding(context, maxWidth: 1040, horizontal: 20, top: 0, bottom: 0);
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        CabeceraPlanes(
          titulo: titulo,
          texto: texto,
          prueba: _ctrl.prueba,
          activando: _ctrl.activandoPrueba,
          onPrueba: _usarPrueba,
        ),
        // las tarjetas suben sobre el encabezado
        Transform.translate(offset: const Offset(0, -44), child: Padding(padding: margen, child: _tarjetas(context))),
        Padding(
          padding: margen.copyWith(bottom: 32),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (_ctrl.planes.length > 1) CompararPlanes(planes: _ctrl.planes, elegido: _ctrl.elegido),
            const SizedBox(height: 24),
            const Text(
              'Los precios están en dólares. Antes de pagar ves el valor exacto que se te cobra. '
              'Si renuevas a tiempo conservas tu precio en dólares.',
              style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.kTextSecondary),
            ),
          ]),
        ),
      ],
    );
  }

  Widget _tarjetas(BuildContext context) => LayoutBuilder(builder: _filaDeTarjetas);

  Widget _filaDeTarjetas(BuildContext context, BoxConstraints caja) {
    const espacio = 16.0;
    final planes = _ctrl.planes;
    final enColumnas = esAncho(context) && planes.length > 1;
    final ancho = enColumnas ? (caja.maxWidth - espacio * (planes.length - 1)) / planes.length : caja.maxWidth;
    Widget tarjeta(int i) {
      final PlanVista p = planes[i];
      return TarjetaPlan(
        plan: p,
        ancho: ancho,
        resumen: p.resumen(i == 0 ? null : planes[i - 1]),
        elegido: p == _ctrl.elegido,
        abierta: enColumnas,
        sello: p == _ctrl.suficiente ? 'Le alcanza a tu menú' : p.etiqueta,
        onElegir: () => _ctrl.elegir(p),
      );
    }

    if (enColumnas) {
      return IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (var i = 0; i < planes.length; i++) ...[
            if (i > 0) const SizedBox(width: espacio),
            Expanded(child: tarjeta(i)),
          ],
        ]),
      );
    }
    return Column(children: [
      for (var i = 0; i < planes.length; i++) ...[if (i > 0) const SizedBox(height: espacio), tarjeta(i)],
    ]);
  }
}
