import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../context/auth_context.dart';
import '../../../services/club_service.dart';
import '../models/club.dart';

/// El club de un menú para quien lo está viendo (equivale a useClub.js). [club] null: el negocio no tiene o no cargó, y
/// el menú sigue igual.
class UseClub extends ChangeNotifier {
  UseClub(this.menu, {this.conSesion = false});

  final String menu;
  bool conSesion;
  Club? club;
  bool _cerrado = false;

  Future<void> recargar() async {
    try {
      _recibir(await ClubService.ver(menu));
    } catch (_) {
      // se conserva lo que haya
    }
  }

  Future<void> unirse(bool aceptaPromos) async => _recibir(await ClubService.unirse(menu, aceptaPromos: aceptaPromos));

  Future<void> salir() async {
    await ClubService.salir(menu);
    await recargar();
  }

  void _recibir(Map<String, dynamic> j) {
    if (_cerrado) return;
    final nuevo = Club.fromJson(j);
    club = nuevo.activo ? nuevo : null;
    notifyListeners();
  }

  @override
  void dispose() {
    _cerrado = true;
    super.dispose();
  }
}

/// Mantiene el club de [menu] mientras está en pantalla. Al iniciar o cerrar sesión cambian los puntos.
class ConClub extends StatefulWidget {
  const ConClub({super.key, required this.menu, required this.builder});

  final String menu;
  final Widget Function(BuildContext context, UseClub club) builder;

  @override
  State<ConClub> createState() => _ConClubState();
}

class _ConClubState extends State<ConClub> {
  late final _club = UseClub(widget.menu);
  Object? _usuario = const Object(); // ninguno todavía

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auth = context.watch<AuthContext>();
    final usuario = auth.user?['userCodigo'] ?? auth.user?['email'];
    if (auth.loading || usuario == _usuario) return;
    _usuario = usuario;
    _club
      ..conSesion = auth.isLoggedIn
      ..recargar();
  }

  @override
  void dispose() {
    _club.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _club);
}
