import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import 'package:habitoliving_shared/models/admin.dart';
import 'package:habitoliving_shared/services/app_services.dart';
import 'package:habitoliving_shared/ui/icons.dart';
import 'package:habitoliving_shared/ui/tokens.dart';
import 'package:habitoliving_shared/ui/widgets/app_scaffold.dart';
import 'package:habitoliving_shared/ui/widgets/primitives.dart';
import '../widgets/future_body.dart';

class GatesScreen extends StatefulWidget {
  const GatesScreen({super.key});

  @override
  State<GatesScreen> createState() => _GatesScreenState();
}

class _GatesScreenState extends State<GatesScreen> {
  int _revision = 0;

  Future<void> _add() async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => const _AddGateDialog(),
    );
    if (!mounted || saved != true) return;
    showMessage(context, 'Gate added.');
    setState(() => _revision++);
  }

  Future<void> _delete(Gate gate) async {
    final ok = await confirmDialog(
      context,
      title: 'Delete ${gate.name}?',
      message:
          'Guards assigned to this gate keep working; only the gate record goes.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!ok) return;
    try {
      await AppServices.instance.admin.deleteGate(gate.id);
      if (!mounted) return;
      showMessage(context, 'Gate removed.');
      setState(() => _revision++);
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Gates',
      subtitle: 'Where guards are posted',
      fillBody: true,
      floatingAction: FloatingActionButton.extended(
        onPressed: _add,
        backgroundColor: Tokens.accent,
        foregroundColor: Tokens.accentOn,
        icon: const AppIcon(Icons2.add, size: IconSize.inline),
        label: const Text('Add gate'),
      ),
      body: FutureBody<List<Gate>>(
        key: ValueKey(_revision),
        load: AppServices.instance.admin.gates,
        emptyIcon: Icons2.gate,
        emptyTitle: 'No gates yet',
        emptyMessage:
            'Add the gates of your society so guards can be assigned to them.',
        builder: (context, gates, reload) => ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: Tokens.space9),
          itemCount: gates.length,
          separatorBuilder: (_, _) => const SizedBox(height: Tokens.space2),
          itemBuilder: (context, i) => Panel(
            child: ListRow(
              title: gates[i].name,
              subtitle: '${gates[i].assignedGuards} guards assigned',
              icon: Icons2.gate,
              showChevron: false,
              trailing: IconButton(
                tooltip: 'Delete',
                icon: AppIcon(
                  Icons2.delete,
                  size: IconSize.row,
                  color: Tokens.inkFaint,
                ),
                onPressed: () => _delete(gates[i]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddGateDialog extends StatefulWidget {
  const _AddGateDialog();

  @override
  State<_AddGateDialog> createState() => _AddGateDialogState();
}

class _AddGateDialogState extends State<_AddGateDialog> {
  static const _types = {
    'MAIN': 'Main',
    'SERVICE': 'Service',
    'VISITOR': 'Visitor',
    'DELIVERY': 'Delivery',
    'EMERGENCY': 'Emergency',
  };

  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  String _type = 'MAIN';
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await AppServices.instance.admin.createGate(
        name: _name.text.trim(),
        type: _type,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = friendlyError(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        backgroundColor: Tokens.surface,
        scrollable: true,
        title: const Text('New gate'),
        content: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _name,
                readOnly: _saving,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Gate name',
                  hintText: 'Main gate',
                ),
                validator: (value) {
                  final name = value?.trim() ?? '';
                  if (name.isEmpty) return 'Enter a gate name';
                  if (name.length > 100) return 'Use 100 characters or fewer';
                  return null;
                },
              ),
              const SizedBox(height: Tokens.space4),
              DropdownButtonFormField<String>(
                initialValue: _type,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Gate type'),
                items: [
                  for (final entry in _types.entries)
                    DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    ),
                ],
                onChanged: _saving ? null : (value) => _type = value ?? _type,
              ),
              if (_error != null) ...[
                const SizedBox(height: Tokens.space3),
                Text(_error!, style: TextStyle(color: Tokens.danger)),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: Text(_saving ? 'Adding…' : 'Add gate'),
          ),
        ],
      ),
    );
  }
}
