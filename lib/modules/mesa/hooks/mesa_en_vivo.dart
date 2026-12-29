import 'dart:convert';

import 'package:stomp_dart_client/stomp.dart';
import 'package:stomp_dart_client/stomp_config.dart';

import '../../../services/api.dart';
import '../../../services/api_client.dart';
import '../../../services/clave_mesa.dart';

/// Avisos de la mesa a este celular: MESA_CUENTA, MESA_CERRADA, MESA_RETIRADO… (equivale a useMesaEnVivo.js).
class MesaEnVivo {
  MesaEnVivo(this.qr, this.alLlegar);

  final String qr;
  final void Function(String tipo) alLlegar;
  StompClient? _cliente;
  bool _cerrado = false;

  Future<void> abrir() async {
    final token = ApiClient.instance.tokenProvider?.call();
    final clave = await ClaveMesa.encabezados();
    if (_cerrado) return;
    _cliente = StompClient(
      config: StompConfig(
        url: '$kWsBase/ws',
        stompConnectHeaders: token == null ? {'X-Mesa': qr} : {'Authorization': 'Bearer $token'},
        webSocketConnectHeaders: clave,
        reconnectDelay: const Duration(seconds: 5),
        connectionTimeout: const Duration(seconds: 10),
        heartbeatIncoming: const Duration(seconds: 10),
        heartbeatOutgoing: const Duration(seconds: 10),
        onConnect: (_) {
          _cliente?.subscribe(
            destination: '/user/queue/mesa',
            callback: (f) {
              try {
                _avisar('${(jsonDecode(f.body ?? '{}') as Map)['tipo'] ?? ''}');
              } catch (_) {
                // aviso ilegible: se refresca igual cada tanto
              }
            },
          );
          _avisar('MESA_CUENTA'); // lo que haya cambiado mientras no había conexión
        },
      ),
    )..activate();
  }

  void _avisar(String tipo) {
    if (!_cerrado) alLlegar(tipo);
  }

  void cerrar() {
    _cerrado = true;
    _cliente?.deactivate();
  }
}
