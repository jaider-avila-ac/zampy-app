import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../context/auth_context.dart';
import '../../menu/public/hooks/orden.dart';
import '../components/entrada_mesa.dart';
import '../components/mesa_dentro.dart';
import '../components/pantalla_mesa.dart';
import '../hooks/use_mesa_cliente.dart';

/// /mesa/:qr — lo que abre el QR de una mesa (equivale a MesaClientePage.jsx). Tener el enlace no da permiso: lo decide
/// el servidor.
class MesaClientePage extends StatefulWidget {
  const MesaClientePage({super.key, required this.qr});

  final String qr;

  @override
  State<MesaClientePage> createState() => _MesaClientePageState();
}

class _MesaClientePageState extends State<MesaClientePage> {
  late final _ctrl = UseMesaCliente(widget.qr)..addListener(_cambio);
  Object? _usuario;
  bool _primera = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auth = context.watch<AuthContext>();
    if (auth.loading) return;
    final usuario = auth.user?['userCodigo'] ?? auth.user?['email'];
    if (!_primera && usuario == _usuario) return;
    _primera = false;
    _usuario = usuario;
    _ctrl.conSesion(auth.isLoggedIn);
  }

  // lo que quedó sin enviar en una visita anterior no aparece en la siguiente
  void _cambio() {
    if (_ctrl.mesa?.dentro == false) Orden.olvidar(widget.qr);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _ctrl,
        builder: (context, _) {
          final mesa = _ctrl.mesa;
          if (mesa == null) {
            if (_ctrl.error == null) return const CargandoMesa();
            return _ctrl.noExiste
                ? const PantallaMesa(
                    titulo: 'Este enlace no corresponde a ninguna mesa', texto: 'Vuelve a escanear el código o habla con el mesero.')
                : PantallaMesa(titulo: 'No pudimos abrir la mesa', texto: _ctrl.error);
          }
          // al iniciar sesión se vuelve a armar: cambia con quién se conecta a los avisos
          if (mesa.dentro) return MesaDentro(key: ValueKey(_usuario), qr: widget.qr, mesa: mesa, onFuera: _ctrl.cargar);
          final auth = context.read<AuthContext>();
          return EntradaMesa(
            qr: widget.qr,
            mesa: mesa,
            seCerro: _ctrl.seCerro,
            usuario: auth.isLoggedIn ? auth.displayName : null,
            onEntrar: _ctrl.entrar,
          );
        },
      );
}
