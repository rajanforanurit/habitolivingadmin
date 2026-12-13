import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import 'package:habitoliving_shared/models/admin.dart';
import 'package:habitoliving_shared/models/ops.dart';
import 'package:habitoliving_shared/services/app_services.dart';
import 'package:habitoliving_shared/services/format.dart';
import 'package:habitoliving_shared/ui/icons.dart';
import 'package:habitoliving_shared/ui/tokens.dart';
import 'package:habitoliving_shared/ui/widgets/app_scaffold.dart';
import 'package:habitoliving_shared/ui/widgets/primitives.dart';
import 'package:habitoliving_shared/ui/widgets/status.dart';
import '../widgets/future_body.dart';
import '../widgets/property_info_form.dart';
import 'super_societies_tab.dart';
import 'super_property_units_screen.dart';
import 'super_society_administrators_screen.dart';
import 'super_society_vendors_screen.dart';

class _Detail {
  const _Detail(this.society, this.info, this.administration);
  final PlatformSociety society;
  final SocietyInfo info;

  final SocietyAdministration? administration;
}

class SuperSocietyDetailScreen extends StatefulWidget {
  const SuperSocietyDetailScreen({super.key, required this.societyId});

  final String societyId;

  @override
  State<SuperSocietyDetailScreen> createState() =>
      _SuperSocietyDetailScreenState();
}

class _SuperSocietyDetailScreenState extends State<SuperSocietyDetailScreen> {
  int _revision = 0;
  bool _busy = false;

  Future<_Detail> _load() async {
    final api = AppServices.instance.superAdmin;
    final results = await Future.wait<Object?>([
      api.society(widget.societyId),
      api.societyInfo(widget.societyId),
      api
          .administration(widget.societyId)
          .then<SocietyAdministration?>((v) => v)
          .catchError((Object _) => null),
    ]);
    return _Detail(
      results[0] as PlatformSociety,
      results[1] as SocietyInfo,
      results[2] as SocietyAdministration?,
    );
  }

  Future<void> _run(Future<void> Function() action, String done) async {
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return;
      showMessage(context, done);
      setState(() => _revision++);
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deactivate(_Detail d) async {
    final reason = await promptText(
      context,
      title: 'Deactivate ${d.society.name}?',
      hint: 'Reason (optional)',
      confirmLabel: 'Deactivate',
      destructive: true,
    );
    if (reason == null) return;
    await _run(
      () => AppServices.instance.superAdmin.deactivateSociety(
        d.society.id,
        reason: reason,
      ),
      'Society deactivated. Its users can no longer sign in.',
    );
  }

  Future<void> _open(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    if (mounted) setState(() => _revision++);
  }

  Future<void> _renameSociety(_Detail d) async {
    final name = await showRenameDialog(
      context,
      title: 'Rename property',
      label: 'Property / society name',
      initial: d.society.name,
      maxLength: 200,
    );
    if (name == null || name == d.society.name || !mounted) return;
    if (name.length < 2) {
      showMessage(context, 'Use at least 2 characters.', error: true);
      return;
    }
    await _run(
      () => AppServices.instance.superAdmin.updateSociety(d.society.id, {
        'name': name,
      }),
      'Renamed to $name.',
    );
  }

  Future<void> _renameUnits(_Detail d) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => SuperPropertyUnitsScreen(
          societyId: d.society.id,
          societyName: d.society.name,
        ),
      ),
    );
    if (changed == true && mounted) setState(() => _revision++);
  }

  Future<void> _editProperty(_Detail d) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => _PropertyEditScreen(
          societyId: d.society.id,
          societyName: d.society.name,
          info: d.info,
        ),
      ),
    );
    if (saved == true && mounted) {
      showMessage(context, 'Property details saved.');
      setState(() => _revision++);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Society',
      fillBody: true,
      body: FutureBody<_Detail>(
        key: ValueKey(_revision),
        load: _load,
        builder: (context, d, reload) {
          final s = d.society;
          final raw = s.rawStatus;
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: Tokens.space8),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      s.name,
                      style: TextStyle(
                        fontFamily: Tokens.fontFamily,
                        fontSize: Tokens.typeLg,
                        fontWeight: FontWeight.w600,
                        color: Tokens.ink,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Rename ${s.name}',
                    onPressed: _busy ? null : () => _renameSociety(d),
                    icon: AppIcon(
                      Icons2.edit,
                      size: IconSize.row,
                      color: Tokens.accent,
                    ),
                  ),
                  StatusBadge(
                    label: societyStatusLabel(raw),
                    tone: societyTone(raw),
                  ),
                ],
              ),
              const SizedBox(height: Tokens.space4),
              if (raw == 'ACTIVE')
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => _deactivate(d),
                  icon: const AppIcon(Icons2.cancel, size: IconSize.inline),
                  label: const Text('Deactivate society'),
                )
              else
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Tokens.accent,
                    foregroundColor: Tokens.accentOn,
                  ),
                  onPressed: _busy
                      ? null
                      : () => _run(
                          () => AppServices.instance.superAdmin.activateSociety(
                            s.id,
                          ),
                          'Society activated.',
                        ),
                  icon: const AppIcon(Icons2.success, size: IconSize.inline),
                  label: const Text('Activate society'),
                ),
              const SizedBox(height: Tokens.space5),
              const SectionLabel('Overview'),
              const SizedBox(height: Tokens.space2),
              Panel(
                child: Column(
                  children: [
                    if (s.code != null)
                      DetailRow(label: 'Society code', value: s.code!),
                    DetailRow(
                      label: 'Property type',
                      value: PropertyKind.label(
                        d.info.propertyType ?? s.propertyType,
                      ),
                    ),
                    if (d.info.propertyDetails.totalUnits != null)
                      DetailRow(
                        label:
                            (d.info.propertyType ?? s.propertyType) ==
                                PropertyKind.singleFamily
                            ? 'Total houses'
                            : 'Total units',
                        value: '${d.info.propertyDetails.totalUnits}',
                      ),
                    DetailRow(
                      label: 'Location',
                      value:
                          [
                            s.city,
                            s.state,
                          ].whereType<String>().join(', ').isEmpty
                          ? '—'
                          : [s.city, s.state].whereType<String>().join(', '),
                    ),
                    if (s.plan != null)
                      DetailRow(label: 'Plan', value: s.plan!),
                    DetailRow(label: 'Residents', value: '${s.residentCount}'),
                    if (s.createdAt != null)
                      DetailRow(label: 'Created', value: Fmt.date(s.createdAt)),
                  ],
                ),
              ),
              const SizedBox(height: Tokens.space5),
              _AdministrationView(
                administration: d.administration,
                onManage: () => _open(
                  SuperSocietyAdministratorsScreen(
                    societyId: s.id,
                    societyName: s.name,
                  ),
                ),
              ),
              const SizedBox(height: Tokens.space5),
              const SectionLabel('Vendors'),
              const SizedBox(height: Tokens.space2),
              Panel(
                child: ListRow(
                  title: 'Vendors',
                  subtitle: 'Add and manage the companies this society hires',
                  icon: Icons2.vendors,
                  dense: true,
                  showChevron: true,
                  onTap: () => _open(
                    SuperSocietyVendorsScreen(
                      societyId: s.id,
                      societyName: s.name,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Tokens.space5),
              SectionLabel(
                'Property',
                trailing: TextButton.icon(
                  onPressed: () => _editProperty(d),
                  icon: const AppIcon(Icons2.edit, size: IconSize.inline),
                  label: const Text('Edit'),
                ),
              ),
              const SizedBox(height: Tokens.space2),
              _PropertyView(details: d.info.propertyDetails),
              if (d.info.propertyDetails.hasLayout) ...[
                const SizedBox(height: Tokens.space3),
                Panel(
                  child: ListRow(
                    title: 'Towers, flats & villas',
                    subtitle: 'Rename any tower, flat or villa',
                    icon: Icons2.edit,
                    dense: true,
                    showChevron: true,
                    onTap: () => _renameUnits(d),
                  ),
                ),
              ],
              const SizedBox(height: Tokens.space5),
              const SectionLabel('Hospitals'),
              const SizedBox(height: Tokens.space2),
              _HospitalsView(hospitals: d.info.hospitals),
            ],
          );
        },
      ),
    );
  }
}

class _AdministrationView extends StatelessWidget {
  const _AdministrationView({
    required this.administration,
    required this.onManage,
  });
  final SocietyAdministration? administration;
  final VoidCallback onManage;

  Widget get _label => SectionLabel(
    'Administrators',
    trailing: TextButton.icon(
      onPressed: onManage,
      icon: const AppIcon(Icons2.edit, size: IconSize.inline),
      label: const Text('Manage'),
    ),
  );

  TextStyle get _muted => TextStyle(
    fontFamily: Tokens.fontFamily,
    fontSize: Tokens.typeSm,
    color: Tokens.inkMuted,
    height: 1.4,
  );

  @override
  Widget build(BuildContext context) {
    final a = administration;
    if (a == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionLabel('Administration details'),
          const SizedBox(height: Tokens.space2),
          Panel(
            child: Text(
              'Could not load the administration details. Pull down to refresh.',
              style: _muted,
            ),
          ),
          const SizedBox(height: Tokens.space4),
          _label,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel('Administration details'),
        const SizedBox(height: Tokens.space2),
        Panel(
          child: Column(
            children: [
              if (a.createdAt != null)
                DetailRow(
                  label: 'Created',
                  value: [
                    Fmt.date(a.createdAt),
                    if (a.createdByName != null) 'by ${a.createdByName}',
                  ].join(' '),
                ),
              DetailRow(
                label: 'Administrators',
                value:
                    '${a.administrators.length} (${a.administrators.where((x) => x.isActive).length} active)',
              ),
              if ((a.statusReason ?? '').isNotEmpty)
                DetailRow(label: 'Status note', value: a.statusReason!),
            ],
          ),
        ),
        const SizedBox(height: Tokens.space4),
        _label,
        const SizedBox(height: Tokens.space2),
        if (a.administrators.isEmpty)
          Panel(
            child: Row(
              children: [
                const AppIcon(Icons2.administrators, size: IconSize.row),
                const SizedBox(width: Tokens.space3),
                Expanded(
                  child: Text(
                    'No administrator has been assigned to this society. Tap Manage to add one.',
                    style: _muted,
                  ),
                ),
              ],
            ),
          )
        else
          for (final admin in a.administrators) ...[
            _AdministratorCard(admin: admin),
            const SizedBox(height: Tokens.space3),
          ],
      ],
    );
  }
}

class _AdministratorCard extends StatelessWidget {
  const _AdministratorCard({required this.admin});
  final AdministratorRecord admin;

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(
      fontFamily: Tokens.fontFamily,
      fontSize: Tokens.typeSm,
      color: Tokens.inkMuted,
    );
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              InitialsAvatar(name: admin.name),
              const SizedBox(width: Tokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      admin.name,
                      style: TextStyle(
                        fontFamily: Tokens.fontFamily,
                        fontWeight: FontWeight.w600,
                        color: Tokens.ink,
                      ),
                    ),
                    Text(
                      [
                        if (admin.designation != null) admin.designation!,
                        if (admin.roleName != null) admin.roleName!,
                      ].join(' · '),
                      style: muted,
                    ),
                  ],
                ),
              ),
              StatusBadge.forStatus(admin.status),
            ],
          ),
          const SizedBox(height: Tokens.space3),
          const Hairline(),
          if (admin.mobile != null)
            DetailRow(label: 'Mobile', value: Fmt.phone(admin.mobile)),
          if (admin.email != null)
            DetailRow(label: 'Email', value: admin.email!),
          DetailRow(
            label: 'Last sign-in',
            value: admin.lastLoginAt == null
                ? 'Never signed in'
                : Fmt.relative(admin.lastLoginAt),
          ),
          if (admin.addedAt != null)
            DetailRow(label: 'Added', value: Fmt.date(admin.addedAt)),
          if (admin.mustChangePassword)
            Padding(
              padding: const EdgeInsets.only(top: Tokens.space2),
              child: Align(
                alignment: Alignment.centerLeft,
                child: const StatusBadge(
                  label: 'Must change password',
                  tone: Tone.warning,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PropertyView extends StatelessWidget {
  const _PropertyView({required this.details});
  final PropertyDetails details;

  @override
  Widget build(BuildContext context) {
    if (details.isEmpty) {
      return Panel(
        child: Text(
          'No property details yet. Residents and the society admin see these once you add them.',
          style: TextStyle(
            fontFamily: Tokens.fontFamily,
            fontSize: Tokens.typeSm,
            color: Tokens.inkMuted,
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Panel(
          child: Column(
            children: [
              if ((details.propertyName ?? '').isNotEmpty)
                DetailRow(label: 'Property', value: details.propertyName!),
              if (details.totalTowers != null && details.totalTowers! > 0)
                DetailRow(label: 'Towers', value: '${details.totalTowers}'),
              if (details.totalFloors != null && details.totalFloors! > 0)
                DetailRow(label: 'Max floors', value: '${details.totalFloors}'),
              if (details.totalUnits != null)
                DetailRow(label: 'Units', value: '${details.totalUnits}'),
              if ((details.parkingInfo ?? '').isNotEmpty)
                DetailRow(label: 'Parking', value: details.parkingInfo!),
              if ((details.description ?? '').isNotEmpty)
                DetailRow(label: 'About', value: details.description!),
              if ((details.notes ?? '').isNotEmpty)
                DetailRow(label: 'Notes', value: details.notes!),
            ],
          ),
        ),
        if (details.towers.isNotEmpty) ...[
          const SizedBox(height: Tokens.space3),
          Panel(
            child: Column(
              children: [
                for (var i = 0; i < details.towers.length; i++) ...[
                  if (i > 0) const Hairline(),
                  ListRow(
                    title: details.towers[i].name,
                    subtitle:
                        '${details.towers[i].totalUnits} ${details.towers[i].totalUnits == 1 ? 'flat' : 'flats'}',
                    icon: Icons2.tower,
                    dense: true,
                  ),
                ],
              ],
            ),
          ),
        ],
        if (details.singleFamily != null) ...[
          const SizedBox(height: Tokens.space3),
          Panel(
            child: DetailRow(
              label: 'Houses',
              value:
                  '${details.singleFamily!.totalHouses} · ${details.singleFamily!.labelAt(0)} … ${details.singleFamily!.labelAt(details.singleFamily!.totalHouses - 1)}',
            ),
          ),
        ],
      ],
    );
  }
}

class _HospitalsView extends StatelessWidget {
  const _HospitalsView({required this.hospitals});
  final List<Hospital> hospitals;

  @override
  Widget build(BuildContext context) {
    if (hospitals.isEmpty) {
      return Panel(
        child: Text(
          'No hospitals added.',
          style: TextStyle(
            fontFamily: Tokens.fontFamily,
            fontSize: Tokens.typeSm,
            color: Tokens.inkMuted,
          ),
        ),
      );
    }
    return Panel(
      child: Column(
        children: [
          for (var i = 0; i < hospitals.length; i++) ...[
            if (i > 0) const Hairline(),
            ListRow(
              title: hospitals[i].name,
              subtitle: [
                Fmt.phone(hospitals[i].phone),
                if (hospitals[i].distanceKm != null)
                  '${hospitals[i].distanceKm} km',
                if (hospitals[i].open24x7) '24×7',
              ].join(' · '),
              icon: Icons2.emergency,
              dense: true,
            ),
          ],
        ],
      ),
    );
  }
}

class _PropertyEditScreen extends StatefulWidget {
  const _PropertyEditScreen({
    required this.societyId,
    required this.societyName,
    required this.info,
  });
  final String societyId;
  final String societyName;
  final SocietyInfo info;

  @override
  State<_PropertyEditScreen> createState() => _PropertyEditScreenState();
}

class _PropertyEditScreenState extends State<_PropertyEditScreen> {
  final _property = GlobalKey<PropertyInfoEditorState>();
  bool _busy = false;
  String? _error;

  Future<void> _save() async {
    final editor = _property.currentState!;
    final problem = editor.validate();
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await AppServices.instance.superAdmin.setPropertyInfo(
        widget.societyId,
        propertyType: editor.propertyType,
        propertyDetails: editor.details,
        hospitals: editor.hospitals,
        renames: editor.renames,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Property details',
      subtitle: widget.societyName,
      bottom: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Tokens.space5),
          child: FilledButton(
            onPressed: _busy ? null : _save,
            style: FilledButton.styleFrom(
              backgroundColor: Tokens.accent,
              foregroundColor: Tokens.accentOn,
              minimumSize: const Size.fromHeight(48),
            ),
            child: _busy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Only the platform team can change this. The society admin, residents and guards see it read-only. Existing houses, villas, flats and towers can be renamed here (tap a flat to rename it) and keep their residents and history. New ones can be added with + or a higher count; existing ones cannot be removed.',
            style: TextStyle(
              fontFamily: Tokens.fontFamily,
              fontSize: Tokens.typeSm,
              color: Tokens.inkMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: Tokens.space5),
          PropertyInfoEditor(
            key: _property,
            initialDetails: widget.info.propertyDetails,
            initialHospitals: widget.info.hospitals,
            initialPropertyName: widget.societyName,
            initialPropertyType: widget.info.propertyType,
            layoutRequired:
                widget.info.propertyType != null ||
                widget.info.propertyDetails.hasLayout,
            lockType: widget.info.propertyType != null,
          ),
          if (_error != null) ...[
            const SizedBox(height: Tokens.space4),
            Text(
              _error!,
              style: TextStyle(
                fontFamily: Tokens.fontFamily,
                fontSize: Tokens.typeSm,
                color: Tokens.danger,
              ),
            ),
          ],
          const SizedBox(height: Tokens.space6),
        ],
      ),
    );
  }
}
