import 'package:flutter/material.dart';
import '../../../../services/app_cache.dart';
import '../../../../services/logro_service.dart';
import '../models/logro_model.dart';

// Equivalente a src/modules/growth/achievements/hooks/useLogros.js + la lógica de aplicar de LogrosPage.jsx.
// Los logros son de un menú: su progreso y sus días, que solo se aplican a ese mismo menú (solo el dueño).

String _msg(Object e) => e.toString().replaceFirst('Exception: ', '');

class UseLogros extends ChangeNotifier {
  UseLogros(this.menuCodigo);

  /// Código del menú dueño de estos logros.
  final String menuCodigo;
  String get _cacheKey => 'logros:$menuCodigo';

  List<LogroModel> _logros  = [];
  bool             _loading = true;
  bool             _error   = false;
  bool             _disposed = false;

  // Aplicar recompensas al menú
  final Set<String> _selected = {};
  bool              _applying = false;
  String            _actionError = '';
  String            _success = '';
  // Se reutiliza el requestId mientras no cambie la operación: un reintento tras
  // un fallo de red no aplica los días dos veces.
  String _operationKey = '';
  String _requestId = '';

  List<LogroModel> get logros        => _logros;
  bool             get loading       => _loading;
  bool             get error         => _error;
  List<LogroModel> get desbloqueados => _logros.where((l) =>  l.desbloqueado).toList();
  List<LogroModel> get pendientes    => _logros.where((l) => !l.desbloqueado).toList();
  List<LogroModel> get disponibles   => desbloqueados.where((l) => l.disponible).toList();

  Set<String> get selected    => _selected;
  bool        get applying    => _applying;
  String      get actionError => _actionError;
  String      get success     => _success;
  bool get puedeAplicar => _selected.isNotEmpty && !_applying;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> load() async {
    // Stale-while-revalidate: mostrar caché inmediatamente
    final cached = AppCache.get(_cacheKey);
    if (cached is List) {
      _logros  = cached.whereType<Map>()
          .map((e) => LogroModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      _loading = false;
    }
    _error = false;
    _notify();
    await _loadLogros();
  }

  Future<void> _loadLogros() async {
    try {
      final raw = await LogroService.delMenu(menuCodigo);
      AppCache.set(_cacheKey, raw);
      _logros = raw.map(LogroModel.fromJson).toList();
      _error = false;
    } catch (_) {
      AppCache.markStale(_cacheKey);
      // Con datos en caché se siguen mostrando; sin ellos se ofrece reintentar.
      _error = _logros.isEmpty;
    }
    _loading = false;
    _notify();
  }

  Future<void> refetch() async {
    _loading = _logros.isEmpty;
    _error = false;
    _notify();
    await _loadLogros();
  }

  void toggleSelected(String codigo) {
    if (!_selected.remove(codigo)) _selected.add(codigo);
    _notify();
  }

  void seleccionarTodo() {
    _selected
      ..clear()
      ..addAll(disponibles.map((l) => l.codigo));
    _notify();
  }

  Future<void> aplicar() async {
    if (_selected.isEmpty || _applying) return;
    final ordenados = [..._selected]..sort();
    final key = ordenados.join(',');
    if (_operationKey != key) {
      _operationKey = key;
      _requestId = LogroService.nuevoRequestId();
    }
    _applying = true;
    _actionError = '';
    _success = '';
    _notify();
    try {
      final r = await LogroService.aplicar(menuCodigo, ordenados, _requestId);
      final dias = (r['diasAplicados'] as num?)?.toInt() ?? 0;
      _success = '$dias días aplicados a este menú.';
      _operationKey = '';
      _requestId = '';
      _selected.clear();
      await _loadLogros();
    } catch (e) {
      final m = _msg(e);
      _actionError = m.isEmpty ? 'No se pudieron aplicar los días.' : m;
    } finally {
      _applying = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
