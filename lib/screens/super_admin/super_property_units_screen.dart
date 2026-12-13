import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import 'package:habitoliving_shared/models/ops.dart';
import 'package:habitoliving_shared/services/app_services.dart';
import 'package:habitoliving_shared/ui/icons.dart';
import 'package:habitoliving_shared/ui/tokens.dart';
import 'package:habitoliving_shared/ui/widgets/app_scaffold.dart';
import 'package:habitoliving_shared/ui/widgets/primitives.dart';
import '../widgets/future_body.dart';

/// Rename towers, flats and villas (Super Admin only).
///
/// Every name has a pencil. A new name replaces the old one everywhere: the
/// layout, and what residents, guards and the society admin see in their apps.
class SuperPropertyUnitsScreen extends StatefulWidget {
  const SuperPropertyUnitsScreen({
    super.key,
    required this.societyId,
    required this.societyName,
  });

  final String societyId;
  final String societyName;

  @override
  State<SuperPropertyUnitsScreen> createState() =>
      _SuperPropertyUnitsScreenState();
}

class _SuperPropertyUnitsScreenState extends State<SuperPropertyUnitsScreen> {
  int _revision = 0;
  String _search = '';

  /// True once anything was renamed, so the detail screen reloads.
  bool _changed = false;

  Future<void> _renameTower(SocietyTowerUnits tower) async {
    final name = await showRenameDialog(
      context,
      title: 'Rename tower',
      label: 'Tower name',
      initial: tower.name,
      maxLength: 60,
    );
    if (name == null || name == tower.name || !mounted) return;
    await _save(
      () => AppServices.instance.superAdmin.renameTower(
        widget.societyId,
        tower.id,
        name,
      ),
      'Tower renamed to $name.',
    );
  }

  Future<void> _renameUnit(SocietyUnit unit, {required bool villa}) async {
    final label = await showRenameDialog(
      context,
      title: villa ? 'Rename villa' : 'Rename flat',
      label: villa ? 'Villa name' : 'Flat number / name',
      initial: unit.label,
      maxLength: 30,
    );
    if (label == null || label == unit.label || !mounted) return;
    await _save(
      () => AppServices.instance.superAdmin.renameUnit(
        widget.societyId,
        unit.id,
        label,
      ),
      '${unit.label} renamed to $label.',
    );
  }

  Future<void> _save(Future<void> Function() action, String done) async {
    try {
      await action();
      if (!mounted) return;
      _changed = true;
      showMessage(context, done);
      setState(() => _revision++);
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
    }
  }

  bool _matches(String text) =>
      _search.isEmpty || text.toLowerCase().contains(_search);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: AppScaffold(
        title: 'Towers, flats & villas',
        subtitle: widget.societyName,
        fillBody: true,
        header: TextField(
          onChanged: (v) => setState(() => _search = v.trim().toLowerCase()),
          decoration: const InputDecoration(
            labelText: 'Search by name',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        body: FutureBody<SocietyUnits>(
          key: ValueKey(_revision),
          load: () =>
              AppServices.instance.superAdmin.societyUnits(widget.societyId),
          isEmpty: (units) => units.isEmpty,
          emptyIcon: Icons2.tower,
          emptyTitle: 'No units yet',
          emptyMessage:
              'Add towers, flats or villas from Property details first.',
          builder: (context, units, reload) {
            final villa = units.propertyType == 'SINGLE_FAMILY';
            final towers = [
              for (final t in units.towers)
                if (_matches(t.name) || t.flats.any((f) => _matches(f.label)))
                  t,
            ];
            final loose = units.units.where((u) => _matches(u.label)).toList();
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: Tokens.space8),
              children: [
                Text(
                  'Tap the pencil next to a name to change it. The new name '
                  'replaces the old one in the Admin, Resident and Guard apps.',
                  style: TextStyle(
                    fontFamily: Tokens.fontFamily,
                    fontSize: Tokens.typeSm,
                    color: Tokens.inkMuted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: Tokens.space4),
                for (final tower in towers) ...[
                  _EditableRow(
                    title: tower.name,
                    subtitle:
                        '${tower.flats.length} ${tower.flats.length == 1 ? 'flat' : 'flats'}',
                    icon: Icons2.tower,
                    strong: true,
                    tooltip: 'Rename tower ${tower.name}',
                    onEdit: () => _renameTower(tower),
                  ),
                  Panel(
                    child: Column(
                      children: [
                        for (final (i, flat) in tower.flats
                            .where(
                              (f) => _matches(tower.name) || _matches(f.label),
                            )
                            .indexed) ...[
                          if (i > 0) const Hairline(),
                          _EditableRow(
                            title: flat.label,
                            tooltip: 'Rename flat ${flat.label}',
                            onEdit: () => _renameUnit(flat, villa: false),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: Tokens.space4),
                ],
                if (loose.isNotEmpty) ...[
                  SectionLabel(villa ? 'Villas' : 'Other units'),
                  const SizedBox(height: Tokens.space2),
                  Panel(
                    child: Column(
                      children: [
                        for (final (i, unit) in loose.indexed) ...[
                          if (i > 0) const Hairline(),
                          _EditableRow(
                            title: unit.label,
                            icon: villa ? Icons2.home : null,
                            tooltip:
                                'Rename ${villa ? 'villa' : 'unit'} ${unit.label}',
                            onEdit: () => _renameUnit(unit, villa: villa),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _EditableRow extends StatelessWidget {
  const _EditableRow({
    required this.title,
    required this.tooltip,
    required this.onEdit,
    this.subtitle,
    this.icon,
    this.strong = false,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool strong;
  final String tooltip;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Tokens.space1),
      child: Row(
        children: [
          if (icon != null) ...[
            AppIcon(icon!, size: IconSize.row, color: Tokens.inkMuted),
            const SizedBox(width: Tokens.space3),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: Tokens.fontFamily,
                    fontSize: strong ? Tokens.typeBase : Tokens.typeSm,
                    fontWeight: strong ? FontWeight.w600 : FontWeight.w500,
                    color: Tokens.ink,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontFamily: Tokens.fontFamily,
                      fontSize: Tokens.typeXs,
                      color: Tokens.inkMuted,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: tooltip,
            onPressed: onEdit,
            icon: AppIcon(Icons2.edit, size: IconSize.row, color: Tokens.accent),
          ),
        ],
      ),
    );
  }
}

/// A one-field dialog pre-filled with the current name. Returns the trimmed
/// new name, or null when cancelled.
Future<String?> showRenameDialog(
  BuildContext context, {
  required String title,
  required String label,
  required String initial,
  int maxLength = 60,
}) async {
  final controller = TextEditingController(text: initial);
  String? error;
  final result = await showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        backgroundColor: Tokens.surface,
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: maxLength,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(labelText: label, errorText: error),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Tokens.accent),
            onPressed: () {
              final text = controller.text.trim();
              if (text.isEmpty) {
                setState(() => error = 'Enter a name.');
                return;
              }
              Navigator.of(ctx).pop(text);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
  // Not disposed here: the dialog is still animating out with this controller.
  return result;
}
