import 'package:flutter/material.dart';

import '../../../../../services/live_editor_service.dart';
import '../../../../../shared/app_colors.dart';
import '../editor_models.dart';
import 'grupo_sheet.dart';

class GroupsLiveTab extends StatefulWidget {
  const GroupsLiveTab({super.key, required this.menu, required this.onChanged});

  final LiveMenu menu;
  final Future<void> Function() onChanged;

  @override
  State<GroupsLiveTab> createState() => _GroupsLiveTabState();
}

class _GroupsLiveTabState extends State<GroupsLiveTab> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      await widget.onChanged();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: AppColors.kRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openForm([LiveGroup? group]) async {
    final guardado = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (_) => GrupoSheet(
        menuCodigo: widget.menu.codigo,
        grupo: group,
        orden: group?.order ?? widget.menu.groups.length,
      ),
    );
    if (guardado == true) await _run(() async {});
  }

  Future<void> _delete(LiveGroup group) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar grupo'),
        content: Text('¿Eliminar "${group.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.kRed),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _run(
        () => LiveEditorService.deleteGroup(widget.menu.codigo, group.codigo),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final groups = widget.menu.groups;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Row(
            children: [
              Text(
                '${groups.length} grupos',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.kTextMuted,
                ),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: _busy ? null : () => _openForm(),
                icon: const Icon(Icons.add, size: 15),
                label: const Text('Nuevo'),
              ),
            ],
          ),
        ),
        Expanded(
          child: groups.isEmpty
              ? const Center(child: Text('Sin grupos de opciones.'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 30),
                  itemCount: groups.length,
                  itemBuilder: (_, i) {
                    final g = groups[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.kCardBorder),
                      ),
                      child: ListTile(
                        onTap: _busy ? null : () => _openForm(g),
                        title: Text(
                          g.name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          '${g.items.length} opciones · ${g.isActive ? 'Activo' : 'Inactivo'}${g.informativo ? ' · Informativo' : ''}',
                          style: const TextStyle(fontSize: 10),
                        ),
                        trailing: IconButton(
                          onPressed: _busy ? null : () => _delete(g),
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: AppColors.kRed,
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
