import 'package:habitoliving_shared/services/errors.dart';
import 'package:flutter/material.dart';
import 'package:habitoliving_shared/models/maid.dart';
import 'package:habitoliving_shared/services/api/maids_api.dart';
import 'package:habitoliving_shared/services/app_services.dart';
import 'package:habitoliving_shared/services/format.dart';
import 'package:habitoliving_shared/services/maid_roster_controller.dart';
import 'package:habitoliving_shared/ui/tokens.dart';
import 'package:habitoliving_shared/ui/widgets/app_scaffold.dart';
import 'package:habitoliving_shared/ui/widgets/maid_editor.dart';
import 'package:habitoliving_shared/ui/widgets/states.dart';

import '../../app.dart';

class MaidsScreen extends StatefulWidget {
  const MaidsScreen({super.key});

  @override
  State<MaidsScreen> createState() => _MaidsScreenState();
}

class _MaidsScreenState extends State<MaidsScreen> {
  late final _roster = MaidRosterController(
    MaidsApi.admin(AppServices.instance.api),
    AppServices.instance.socket,
  );
  String _search = '';
  final _updating = <String>{};

  @override
  void initState() {
    super.initState();
    _roster.addListener(_updated);
  }

  void _updated() => setState(() {});

  @override
  void dispose() {
    _roster.dispose();
    super.dispose();
  }

  Future<void> _edit([MaidProfile? maid]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => MaidEditor(api: _roster.api, maid: maid),
      ),
    );
    if (mounted && saved == true) await _roster.reload();
  }

  Future<void> _toggleStatus(MaidProfile maid) async {
    final active = maid.status == 'VERIFIED';
    if (active) {
      final confirmed = await confirmDialog(
        context,
        title: 'Suspend ${maid.name}?',
        message:
            'Their profile and attendance history will be kept. Guards can mark attendance again after you reactivate the profile.',
        confirmLabel: 'Suspend',
      );
      if (!mounted || !confirmed) return;
    }
    setState(() => _updating.add(maid.id));
    try {
      await _roster.api.update(maid.id, {
        'status': active ? 'SUSPENDED' : 'VERIFIED',
      });
      if (!mounted) return;
      await _roster.reload();
    } catch (error) {
      if (mounted) showMessage(context, friendlyError(error), error: true);
    } finally {
      if (mounted) setState(() => _updating.remove(maid.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final maids = _roster.roster?.maids
        .where((maid) => maid.matches(_search))
        .toList();
    final error = _roster.error;
    final canManage = _roster.roster?.canManage == true;
    return AppScaffold(
      title: 'Daily Help',
      onRefresh: _roster.reload,
      actions: [
        if (canManage)
          HeaderAction(
            icon: Icons.add_rounded,
            tooltip: 'Add Daily Help',
            onPressed: _edit,
          ),
      ],
      header: TextField(
        onChanged: (query) =>
            setState(() => _search = query.trim().toLowerCase()),
        decoration: const InputDecoration(
          labelText: 'Search by name, mobile, work or property',
          prefixIcon: Icon(Icons.search_rounded),
        ),
      ),
      fillBody: true,
      body: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (error != null)
            SliverToBoxAdapter(
              child: ErrorState(message: error, onRetry: _roster.reload),
            ),
          if (_roster.roster?.canManage == false)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  Tokens.gutter,
                  0,
                  Tokens.gutter,
                  12,
                ),
                child: Text(
                  'Adding and editing Daily Help requires a backend update.',
                ),
              ),
            ),
          if (maids == null && error == null)
            const SliverToBoxAdapter(child: LoadingList(rows: 3)),
          if (maids != null && maids.isEmpty)
            SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.people_outline_rounded,
                title: _search.isEmpty
                    ? 'No Daily Help yet'
                    : 'No matching Daily Help',
                message: _search.isEmpty
                    ? 'Add a Daily Help to make their profile available to guards.'
                    : null,
              ),
            ),
          if (maids != null)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                Tokens.gutter,
                0,
                Tokens.gutter,
                Tokens.space7,
              ),
              sliver: SliverList.separated(
                itemCount: maids.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final maid = maids[index];
                  return _MaidTile(
                    maid: maid,
                    busy: _updating.contains(maid.id),
                    canManage: canManage,
                    onEdit: () => _edit(maid),
                    onStatus: () => _toggleStatus(maid),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _MaidTile extends StatelessWidget {
  const _MaidTile({
    required this.maid,
    required this.busy,
    required this.canManage,
    required this.onEdit,
    required this.onStatus,
  });

  final MaidProfile maid;
  final bool busy;
  final bool canManage;
  final VoidCallback onEdit;
  final VoidCallback onStatus;

  @override
  Widget build(BuildContext context) {
    final active = maid.status == 'VERIFIED';
    final status = switch (maid.status) {
      'VERIFIED' => 'Active',
      'PENDING_VERIFICATION' => 'Pending review',
      'REJECTED' => 'Rejected',
      _ => 'Suspended',
    };
    final info = [
      if (maid.startTime != null && maid.endTime != null)
        '${maid.startTime}–${maid.endTime}',
      if (maid.properties.isEmpty)
        'No properties assigned'
      else
        maid.properties.map((property) => property.label).join(', '),
    ];
    final text = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Tokens.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Tokens.radiusMd),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 4, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: MaidAvatar(photoFileId: maid.photoFileId),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    maid.name,
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(maid.workType, style: text.bodyMedium),
                  const SizedBox(height: 2),
                  Text(
                    maid.mobile == null
                        ? 'No mobile number — edit to add one'
                        : Fmt.phone(maid.mobile),
                    style: text.bodyMedium?.copyWith(
                      color: maid.mobile == null ? Tokens.danger : Tokens.ink,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    info.join(' · '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(color: Tokens.inkMuted),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    status,
                    style: text.labelMedium?.copyWith(
                      color: maid.status == 'VERIFIED'
                          ? Tokens.ink
                          : Tokens.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (canManage)
              PopupMenuButton<void>(
                tooltip: 'Manage ${maid.name}',
                enabled: !busy,
                itemBuilder: (_) => [
                  PopupMenuItem(
                    onTap: onEdit,
                    child: const Text('Edit profile'),
                  ),
                  PopupMenuItem(
                    onTap: onStatus,
                    child: Text(
                      active
                          ? 'Suspend'
                          : maid.status == 'PENDING_VERIFICATION'
                          ? 'Verify'
                          : 'Reactivate',
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
