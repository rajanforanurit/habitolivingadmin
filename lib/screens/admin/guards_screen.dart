import 'package:habitoliving_shared/services/errors.dart';
import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import 'package:habitoliving_shared/models/admin.dart';
import 'package:habitoliving_shared/services/app_services.dart';
import 'package:habitoliving_shared/services/phone.dart';
import 'package:habitoliving_shared/ui/icons.dart';
import 'package:habitoliving_shared/ui/tokens.dart';
import 'package:habitoliving_shared/ui/widgets/app_scaffold.dart';
import 'package:habitoliving_shared/ui/widgets/primitives.dart';
import 'package:habitoliving_shared/ui/widgets/states.dart';
import 'package:habitoliving_shared/ui/widgets/status.dart';

import '../widgets/staff_photo.dart';

class GuardsScreen extends StatefulWidget {
  const GuardsScreen({super.key});

  @override
  State<GuardsScreen> createState() => _GuardsScreenState();
}

class _GuardsScreenState extends State<GuardsScreen> {
  int _revision = 0;
  late Future<List<Guard>> _guards = _load();

  Future<List<Guard>> _load() => AppServices.instance.admin.guards();

  void _reload() => setState(() {
    _guards = _load();
    _revision++;
  });

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Guards',
      subtitle: 'Who watches the gates',
      floatingAction: FloatingActionButton(
        tooltip: 'Add guard',
        onPressed: () async {
          final created = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const GuardCreateScreen()),
          );
          if (created == true) _reload();
        },
        backgroundColor: Tokens.accent,
        foregroundColor: Tokens.accentOn,
        child: const AppIcon(Icons2.add, size: IconSize.hero),
      ),
      body: FutureBuilder<List<Guard>>(
        key: ValueKey(_revision),
        future: _guards,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingList();
          }
          if (snapshot.hasError) {
            return ErrorState(message: snapshot.error!, onRetry: _reload);
          }
          final items = snapshot.data ?? const <Guard>[];
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons2.guard,
              title: 'No guards registered',
              message:
                  'Register the people on gate duty. Each guard signs in with '
                  'their mobile and a password you set here.',
            );
          }
          return ListView(
            padding: const EdgeInsets.only(bottom: Tokens.space8),
            children: [
              for (var i = 0; i < items.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Tokens.space4,
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i == items.length - 1 ? 0 : Tokens.space2,
                    ),
                    child: _Card(guard: items[i], onChanged: _reload),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.guard, required this.onChanged});

  final Guard guard;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final inactive = guard.status.toUpperCase() != 'ACTIVE';
    return InkWell(
      borderRadius: BorderRadius.circular(Tokens.radiusMd),
      onTap: () async {
        final saved = await showDialog<bool>(
          context: context,
          builder: (_) => _EditGuardDialog(guard: guard),
        );
        if (saved == true) {
          onChanged();
          if (context.mounted) showMessage(context, 'Guard updated.');
        }
      },
      child: Container(
        padding: EdgeInsets.all(Tokens.space3),
        decoration: BoxDecoration(
          color: Tokens.surface,
          borderRadius: BorderRadius.circular(Tokens.radiusMd),
          border: Border.all(color: Tokens.line),
        ),
        child: Row(
          children: [
            StaffAvatar(name: guard.name, photoFileId: guard.photoFileId),
            SizedBox(width: Tokens.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    guard.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: Tokens.fontFamily,
                      fontSize: Tokens.typeSm,
                      fontWeight: FontWeight.w600,
                      color: Tokens.ink,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    [
                      if (guard.phone != null) guard.phone!,
                      if (guard.gate != null) guard.gate!,
                      if (guard.shift != null) guard.shift!,
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: Tokens.fontFamily,
                      fontSize: Tokens.typeXs,
                      color: Tokens.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (guard.onDuty)
              Padding(
                padding: EdgeInsets.only(right: Tokens.space2),
                child: MetaTag('On duty'),
              ),
            IconButton(
              tooltip: inactive ? 'Remove' : 'Deactivate',
              icon: AppIcon(
                Icons2.delete,
                size: IconSize.row,
                color: Tokens.inkFaint,
              ),
              onPressed: () async {
                final ok = await confirmDialog(
                  context,
                  title: inactive
                      ? 'Remove ${guard.name}?'
                      : 'Deactivate ${guard.name}?',
                  message: inactive
                      ? 'They are already inactive. Removing deletes their gate assignment.'
                      : 'This guard will lose access to this society.',
                  confirmLabel: inactive ? 'Remove' : 'Deactivate',
                  destructive: true,
                );
                if (!ok || !context.mounted) return;
                try {
                  final admin = AppServices.instance.admin;
                  if (inactive) {
                    await admin.removeGuard(guard.id);
                  } else {
                    await admin.deactivateGuard(guard.id);
                  }
                  onChanged();
                  if (context.mounted) {
                    showMessage(
                      context,
                      inactive ? 'Guard removed.' : 'Guard deactivated.',
                    );
                  }
                } catch (e) {
                  if (context.mounted) showMessage(context, friendlyError(e), error: true);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _EditGuardDialog extends StatefulWidget {
  const _EditGuardDialog({required this.guard});
  final Guard guard;

  @override
  State<_EditGuardDialog> createState() => _EditGuardDialogState();
}

class _EditGuardDialogState extends State<_EditGuardDialog> {
  late final _name = TextEditingController(text: widget.guard.name);
  late final _mobile = TextEditingController(
    text: IndianMobile.tenDigits(widget.guard.phone),
  );
  late final _photo = StaffPhoto(savedFileId: widget.guard.photoFileId);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _mobile.dispose();
    _photo.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final mobile = _mobile.text.trim();
    if (name.length < 2) {
      setState(() => _error = 'Enter the guard\'s name.');
      return;
    }
    final mobileError = IndianMobile.validate(mobile);
    if (mobileError != null) {
      setState(() => _error = mobileError);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final photo = await _photo.requestField();
      await AppServices.instance.admin.updateGuard(widget.guard.id, {
        if (name != widget.guard.name) 'name': name,
        if (mobile != IndianMobile.tenDigits(widget.guard.phone))
          'mobile': mobile,
        ...photo,
      });
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = friendlyError(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Tokens.surface,
      scrollable: true,
      title: const Text('Edit guard'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StaffPhotoField(
            photo: _photo,
            name: widget.guard.name,
            enabled: !_busy,
          ),
          SizedBox(height: Tokens.space3),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          SizedBox(height: Tokens.space3),
          TextField(
            controller: _mobile,
            keyboardType: TextInputType.number,
            inputFormatters: IndianMobile.inputFormatters,
            maxLength: 10,
            decoration: const InputDecoration(
              labelText: 'Mobile (sign-in)',
              helperText: 'Changing it changes how the guard signs in',
              counterText: '',
            ),
          ),
          if (_error != null) ...[
            SizedBox(height: Tokens.space3),
            Text(
              _error!,
              style: TextStyle(
                fontFamily: Tokens.fontFamily,
                fontSize: Tokens.typeXs,
                color: Tokens.danger,
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _busy ? null : _save,
          style: FilledButton.styleFrom(backgroundColor: Tokens.accent),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class GuardCreateScreen extends StatefulWidget {
  const GuardCreateScreen({super.key});

  @override
  State<GuardCreateScreen> createState() => _GuardCreateScreenState();
}

class _GuardCreateScreenState extends State<GuardCreateScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _password = TextEditingController();
  final _photo = StaffPhoto();
  bool _showPassword = false;

  String _shift = 'GENERAL';
  bool _busy = false;
  String? _error;

  static final _shifts = <(String, String)>[
    ('GENERAL', 'General'),
    ('MORNING', 'Morning'),
    ('AFTERNOON', 'Afternoon'),
    ('NIGHT', 'Night'),
  ];

  @override
  void dispose() {
    _name.dispose();
    _mobile.dispose();
    _password.dispose();
    _photo.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final photoFileId = await _photo.upload();
      await AppServices.instance.admin.createGuard(
        name: _name.text.trim(),
        mobile: _mobile.text.trim(),
        password: _password.text,
        shift: _shift,
        photoFileId: photoFileId,
      );
      if (!mounted) return;
      showMessage(
        context,
        'Guard registered. Share the mobile number and password with them.',
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = friendlyError(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Register a guard',
      subtitle: 'Gate duty starts with these details',
      body: Form(
        key: _form,
        child: ListView(
          padding: EdgeInsets.only(bottom: Tokens.space8),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Tokens.space4),
              child: StaffPhotoField(
                photo: _photo,
                name: _name.text,
                enabled: !_busy,
              ),
            ),
            SizedBox(height: Tokens.space4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Tokens.space4),
              child: TextFormField(
                controller: _name,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                validator: (v) => (v == null || v.trim().length < 2)
                    ? 'Enter their name'
                    : null,
                decoration: const InputDecoration(labelText: 'Full name'),
              ),
            ),
            SizedBox(height: Tokens.space4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Tokens.space4),
              child: TextFormField(
                controller: _mobile,
                keyboardType: TextInputType.number,
                inputFormatters: IndianMobile.inputFormatters,
                maxLength: 10,
                validator: (v) => IndianMobile.validate(v),
                decoration: const InputDecoration(
                  labelText: 'Mobile',
                  helperText: '10-digit mobile number, e.g. 9000000000',
                  counterText: '',
                ),
              ),
            ),
            SizedBox(height: Tokens.space4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Tokens.space4),
              child: TextFormField(
                controller: _password,
                obscureText: !_showPassword,
                autocorrect: false,
                enableSuggestions: false,
                validator: (v) {
                  final p = v ?? '';
                  if (p.length < 8) return 'At least 8 characters';
                  if (!RegExp(r'[a-z]').hasMatch(p))
                    return 'Add a lowercase letter';
                  if (!RegExp(r'[A-Z]').hasMatch(p))
                    return 'Add an uppercase letter';
                  if (!RegExp(r'\d').hasMatch(p)) return 'Add a digit';
                  return null;
                },
                decoration: InputDecoration(
                  labelText: 'Password',
                  helperText:
                      '8+ characters with upper, lower case and a digit',
                  suffixIcon: IconButton(
                    tooltip: _showPassword ? 'Hide password' : 'Show password',
                    icon: Icon(
                      _showPassword ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () =>
                        setState(() => _showPassword = !_showPassword),
                  ),
                ),
              ),
            ),
            SizedBox(height: Tokens.space5),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: Tokens.space4),
              child: Text(
                'Shift',
                style: TextStyle(
                  fontFamily: Tokens.fontFamily,
                  fontSize: Tokens.typeSm,
                  fontWeight: FontWeight.w600,
                  color: Tokens.ink,
                ),
              ),
            ),
            SizedBox(height: Tokens.space3),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Tokens.space4),
              child: Wrap(
                spacing: Tokens.space2,
                runSpacing: Tokens.space2,
                children: [
                  for (final (value, label) in _shifts)
                    CompactFilterChip(
                      label: label,
                      selected: value == _shift,
                      onTap: () => setState(() => _shift = value),
                    ),
                ],
              ),
            ),
            if (_error != null) ...[
              SizedBox(height: Tokens.space4),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: Tokens.space4),
                child: Container(
                  padding: EdgeInsets.all(Tokens.space3),
                  decoration: BoxDecoration(
                    color: Tokens.dangerTint,
                    borderRadius: BorderRadius.circular(Tokens.radiusSm),
                  ),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      fontFamily: Tokens.fontFamily,
                      fontSize: Tokens.typeSm,
                      color: Tokens.danger,
                    ),
                  ),
                ),
              ),
            ],
            SizedBox(height: Tokens.space6),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: Tokens.space4),
              child: FilledButton(
                onPressed: _busy ? null : _create,
                style: FilledButton.styleFrom(
                  backgroundColor: Tokens.accent,
                  minimumSize: const Size.fromHeight(Tokens.controlHeight),
                ),
                child: _busy
                    ? SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Tokens.accentOn,
                        ),
                      )
                    : const Text('Register guard'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
