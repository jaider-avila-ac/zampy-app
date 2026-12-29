import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../../../shared/app_header.dart';
import '../../../shared/responsive.dart';
import '../components/mi_reporte_card.dart';
import '../hooks/use_mis_reportes.dart';

/// Lo que la persona reportó y qué decidió el equipo de Zammpy (equivale a MisReportesPage.jsx).
class MisReportesPage extends StatefulWidget {
  const MisReportesPage({super.key});

  @override
  State<MisReportesPage> createState() => _MisReportesPageState();
}

class _MisReportesPageState extends State<MisReportesPage> {
  final _ctrl = UseMisReportes()..cargar();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.kBgPage,
        appBar: const AppHeader(title: 'Mis reportes'),
        body: RefreshIndicator(
          color: AppColors.kBlue,
          onRefresh: () => _ctrl.cargar(silencioso: true),
          child: ListenableBuilder(
            listenable: _ctrl,
            builder: (context, _) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: contenidoPadding(context, top: 20, bottom: 40),
              children: _contenido(),
            ),
          ),
        ),
      );

  List<Widget> _contenido() {
    if (_ctrl.cargando) {
      return const [Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator(color: AppColors.kBlue)))];
    }
    const texto = TextStyle(fontSize: 14, color: AppColors.kTextSecondary);
    return [
      if (_ctrl.error == null)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
              _ctrl.items.isEmpty
                  ? 'No has reportado nada. Puedes reportar un menú o una reseña desde el menú de cada negocio.'
                  : 'Te avisamos cuando revisemos cada uno.',
              style: texto),
        ),
      for (final r in _ctrl.items) MiReporteCard(reporte: r),
      if (_ctrl.error != null) ...[
        Text(_ctrl.error!, style: const TextStyle(fontSize: 14, color: AppColors.kRed)),
        TextButton(onPressed: _ctrl.cargar, child: const Text('Intentar de nuevo')),
      ],
      if (_ctrl.hayMas)
        TextButton(
          onPressed: _ctrl.cargandoMas ? null : _ctrl.cargarMas,
          child: Text(_ctrl.cargandoMas ? 'Cargando…' : 'Cargar más'),
        ),
    ];
  }
}
