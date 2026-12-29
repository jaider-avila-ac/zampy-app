import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../../../shared/app_header.dart';
import '../components/cocina_en_vivo.dart';

/// La pantalla de quien cocina: solo el tablero, completa, para una tablet fija. El dueño y los editores lo ven en la
/// sección "Cocina" de su panel.
class CocinaPage extends StatelessWidget {
  const CocinaPage({super.key, required this.codigo});

  final String codigo;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.kBgPage,
        appBar: const AppHeader(title: 'Cocina'),
        body: SafeArea(
          child: Padding(padding: const EdgeInsets.fromLTRB(12, 12, 12, 0), child: CocinaEnVivo(menu: codigo)),
        ),
      );
}
