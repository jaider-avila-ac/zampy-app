import 'package:flutter/material.dart';

import '../../../../components/layout/sidebar.dart';
import '../../../../services/mis_menus_service.dart';
import '../../../../shared/app_colors.dart';
import '../../../../shared/app_header.dart';
import '../../../dashboard/models/dashboard_models.dart';
import '../../../orders/components/comun/estados_lista.dart';
import '../live/editor_tabs_bar.dart';

/// El marco de lo que gestionan el dueño y los editores fuera del editor: la misma cabecera y las mismas pestañas, para
/// que la pantalla no "salte" al cambiar. [activa]: la pestaña que se está viendo.
class PaginaGestion extends StatefulWidget {
  const PaginaGestion({super.key, required this.codigo, required this.activa, required this.titulo, required this.builder});

  final String codigo;
  final String activa;
  final String titulo; // mientras carga el nombre del menú
  final Widget Function(BuildContext context, MenuResumen menu) builder;

  @override
  State<PaginaGestion> createState() => _PaginaGestionState();
}

class _PaginaGestionState extends State<PaginaGestion> {
  MenuResumen? _menu;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _error = null);
    try {
      final menu = await MisMenusService.getResumen(widget.codigo);
      if (mounted) setState(() => _menu = menu);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final menu = _menu;
    return Scaffold(
      backgroundColor: AppColors.kBgPage,
      drawer: const AppSidebar(),
      appBar: AppHeader(
        title: menu?.nombre.isNotEmpty == true ? menu!.nombre : widget.titulo,
        subtitle: menu == null ? null : '/${menu.slug}',
      ),
      body: menu == null ? _sinMenu() : _contenido(menu),
    );
  }

  Widget _sinMenu() => _error == null
      ? const CargandoLista()
      : Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ErrorLista(_error!),
            OutlinedButton.icon(onPressed: _cargar, icon: const Icon(Icons.refresh, size: 16), label: const Text('Reintentar')),
          ]),
        );

  Widget _contenido(MenuResumen menu) {
    if (!menu.puedeGestionar) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Solo el dueño o un editor del menú pueden ver esta sección.',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: AppColors.kTextSecondary)),
        ),
      );
    }
    return Column(children: [
      EditorTabsBar(codigo: widget.codigo, active: widget.activa, esPropio: menu.esPropio, atiendeMesas: menu.atiendeMesas),
      Expanded(child: widget.builder(context, menu)),
    ]);
  }
}
