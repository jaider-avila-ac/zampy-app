import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../services/api_client.dart';
import '../../../../services/club_service.dart';
import '../../../club/models/club.dart';
import '../../../orders/hooks/pagina_cursor.dart' show mensaje;
import 'cliente_club.dart';

/// La configuración del club y sus clientes (equivale a useClubMenu.js). Cada cambio responde el club completo y lanza si
/// no se pudo.
class UseClubMenu extends ChangeNotifier {
  UseClubMenu(this.menu);

  final String menu;
  Club? club;
  List<ClienteClub> clientes = const [];
  String? error;

  /// El servidor dice que el plan de este menú no trae el club.
  bool otroPlan = false;
  bool _cerrado = false;

  Future<void> cargar() async {
    try {
      final (c, gente) = await (ClubService.configuracion(menu), ClubService.clientes(menu)).wait;
      club = Club.fromJson(c);
      clientes = gente.map(ClienteClub.fromJson).toList();
      error = null;
    } on ParallelWaitError catch (e) {
      final (a, b) = e.errors as (AsyncError?, AsyncError?);
      final causa = (a ?? b)?.error ?? e;
      otroPlan = causa is ApiException && causa.status == 402;
      error = mensaje(causa, 'No se pudo cargar el club.');
    }
    _avisar();
  }

  Future<void> guardar({bool? activo, int? pesosPorPunto, int? mesesVigencia, int? compraMinima}) async {
    final c = club!;
    _recibir(await ClubService.guardar(menu, {
      'activo': activo ?? c.activo,
      'pesosPorPunto': pesosPorPunto ?? c.pesosPorPunto,
      'mesesVigencia': mesesVigencia ?? c.mesesVigencia,
      'compraMinima': compraMinima ?? c.compraMinima,
    }));
  }

  Future<void> guardarPremio(String? codigo, {required String nombre, required int valor, required int puntos}) async =>
      _recibir(await ClubService.guardarPremio(menu, codigo, {'nombre': nombre, 'valor': valor, 'puntos': puntos}));

  Future<void> eliminarPremio(String codigo) async => _recibir(await ClubService.eliminarPremio(menu, codigo));

  Future<void> recargarClientes() async {
    clientes = (await ClubService.clientes(menu)).map(ClienteClub.fromJson).toList();
    _avisar();
  }

  void _recibir(Map<String, dynamic> j) {
    club = Club.fromJson(j);
    _avisar();
  }

  void _avisar() {
    if (!_cerrado) notifyListeners();
  }

  @override
  void dispose() {
    _cerrado = true;
    super.dispose();
  }
}
