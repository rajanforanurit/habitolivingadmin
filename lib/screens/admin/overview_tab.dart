import 'package:habitoliving_shared/services/errors.dart';
import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import 'package:habitoliving_shared/models/admin.dart';
import 'package:habitoliving_shared/models/json.dart';
import 'package:habitoliving_shared/services/app_services.dart';
import 'package:habitoliving_shared/services/format.dart';
import '../../services/notification_router.dart';
import 'package:habitoliving_shared/ui/icons.dart';
import 'package:habitoliving_shared/ui/tokens.dart';
import 'package:habitoliving_shared/ui/widgets/app_scaffold.dart';
import 'package:habitoliving_shared/ui/widgets/primitives.dart';
import 'package:habitoliving_shared/ui/widgets/states.dart';
import '../widgets/tab_host.dart';
import 'gate_screen.dart';
import 'guards_screen.dart';
import 'maids_screen.dart';
import 'notices_screen.dart';
import '../notifications_inbox_screen.dart';

class OverviewTab extends StatefulWidget {
  const OverviewTab({super.key});

  @override
  State<OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<OverviewTab> with TabHost<OverviewTab> {
  late Future<PageResult<ApprovalRequest>> _approvals;
  late Future<Map<String, dynamic>> _overview;
  late Future<List<EmergencyAlert>> _alerts;

  @override
  void initState() {
    super.initState();
    listenForTabRequests();
    _reload();
  }

  @override
  int get tabCount => 5;

  @override
  void onTabRequest(int index) => NotificationRouter.clearTabRequest();

  void _reload() {
    final admin = AppServices.instance.admin;
    _approvals = admin.approvals(status: 'SUBMITTED', limit: 3);
    _overview = admin.overview();
    _alerts = admin.alerts(status: 'ACTIVE');
  }

  Future<void> _pull() async {
    _reload();
    setState(() {});
    try {
      await Future.wait([_approvals, _overview, _alerts]);
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = AppServices.instance.session;
    return AppScaffold(
      title: 'Overview',
      subtitle: session.societyName,
      onRefresh: _pull,
      actions: [
        HeaderAction(
          icon: Icons2.notifications,
          tooltip: 'Notifications',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const NotificationsInboxScreen()),
          ),
        ),
      ],
      body: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: Tokens.space7),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Tokens.gutter),
            child: _Shortcuts(
              onMaids: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const MaidsScreen())),
              onGate: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const GateScreen())),
              onNotices: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const NoticesScreen())),
              onGuards: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const GuardsScreen())),
            ),
          ),
          const _OverviewHeading('Needs a decision'),
          _Queue(future: _approvals),
          const _OverviewHeading('Active alerts'),
          _AlertStrip(future: _alerts, onResolved: _pull),
          const _OverviewHeading('Building today'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Tokens.gutter),
            child: _Breakdown(future: _overview),
          ),
        ],
      ),
    );
  }
}

class _Queue extends StatelessWidget {
  const _Queue({required this.future});
  final Future<PageResult<ApprovalRequest>> future;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PageResult<ApprovalRequest>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: Tokens.gutter),
            child: Panel(child: LoadingList(rows: 2)),
          );
        }
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: Tokens.gutter),
            child: Panel(
              child: ErrorState(compact: true, message: snapshot.error!),
            ),
          );
        }
        final items = snapshot.data?.items ?? <ApprovalRequest>[];
        if (items.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: Tokens.gutter),
            child: Panel(
              child: EmptyState(
                compact: true,
                icon: Icons2.success,
                title: 'Queue is clear',
                message: 'Nothing is waiting on you right now.',
              ),
            ),
          );
        }
        return Panel(
          margin: EdgeInsets.symmetric(horizontal: Tokens.gutter),
          child: Column(
            children: [
              for (var i = 0; i < items.length && i < 3; i++) ...[
                if (i > 0) const Hairline(indent: Tokens.space3),
                _Row(item: items[i]),
              ],
              Hairline(indent: Tokens.space3),
              InkResponse(
                onTap: () => NotificationRouter.requestTab(1),
                radius: 8,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: Tokens.space2),
                  child: Text(
                    'Open the queue',
                    style: TextStyle(
                      fontFamily: Tokens.fontFamily,
                      fontSize: Tokens.typeXs,
                      fontWeight: FontWeight.w600,
                      color: Tokens.accent,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.item});
  final ApprovalRequest item;

  @override
  Widget build(BuildContext context) {
    return ListRow(
      title: item.title ?? item.entityLabel,
      subtitle: [
        humanize(item.entityType),
        if (item.submittedBy != null) 'from ${item.submittedBy}',
        if (item.submittedAt != null) Fmt.relative(item.submittedAt),
      ].join(' · '),
      leading: const AppIcon(Icons2.approvals, size: IconSize.row),
      onTap: () => NotificationRouter.requestTab(1),
      showChevron: true,
    );
  }
}

class _Breakdown extends StatelessWidget {
  const _Breakdown({required this.future});
  final Future<Map<String, dynamic>> future;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Panel(child: LoadingList(rows: 2));
        }
        if (snapshot.hasError) {
          return Panel(
            child: ErrorState(compact: true, message: snapshot.error!),
          );
        }
        final data = snapshot.data ?? const {};
        final tiles = <Widget>[
          _Tile(
            label: 'Flats',
            value: '${_int(data['flats']) ?? '—'}',
            icon: Icons2.flat,
            onTap: () => NotificationRouter.requestTab(3),
          ),
          _Tile(
            label: 'Occupied',
            value: '${_int(data['occupiedFlats']) ?? '—'}',
            icon: Icons2.residents,
            onTap: () => NotificationRouter.requestTab(3),
          ),
          _Tile(
            label: 'Guards',
            value: '${_int(data['guards']) ?? '—'}',
            icon: Icons2.guard,
            onTap: () => NotificationRouter.requestTab(4),
          ),
          _Tile(
            label: 'Open complaints',
            value: '${_int(data['openComplaints']) ?? '—'}',
            icon: Icons2.complaints,
            onTap: () => NotificationRouter.requestTab(4),
          ),
        ];
        return Panel(
          padding: const EdgeInsets.all(Tokens.space3),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: tiles[0]),
                  Expanded(child: tiles[1]),
                ],
              ),
              const SizedBox(height: Tokens.space2),
              Row(
                children: [
                  Expanded(child: tiles[2]),
                  Expanded(child: tiles[3]),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  int? _int(dynamic v) {
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkResponse(
        onTap: onTap,
        radius: 10,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Tokens.space3,
            vertical: Tokens.space3,
          ),
          child: Row(
            children: [
              AppIcon(icon, size: IconSize.row, color: Tokens.inkMuted),
              SizedBox(width: Tokens.space2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: TextStyle(
                        fontFamily: Tokens.fontFamilyFigure,
                        fontSize: Tokens.typeLg,
                        height: 1.1,
                        fontWeight: FontWeight.w600,
                        color: Tokens.ink,
                      ),
                    ),
                    Text(
                      label,
                      style: TextStyle(
                        fontFamily: Tokens.fontFamily,
                        fontSize: Tokens.typeXs,
                        color: Tokens.inkFaint,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlertStrip extends StatelessWidget {
  const _AlertStrip({required this.future, required this.onResolved});

  final Future<List<EmergencyAlert>> future;
  final Future<void> Function() onResolved;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<EmergencyAlert>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: Tokens.gutter),
            child: Panel(child: LoadingList(rows: 1)),
          );
        }
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: Tokens.gutter),
            child: Panel(
              child: ErrorState(compact: true, message: snapshot.error!),
            ),
          );
        }
        final alerts = snapshot.data ?? const <EmergencyAlert>[];
        if (alerts.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: Tokens.gutter),
            child: Panel(
              child: EmptyState(
                compact: true,
                icon: Icons2.success,
                title: 'Nothing active',
                message: 'No panic alerts are open in the society.',
              ),
            ),
          );
        }
        return Column(
          children: [
            for (final a in alerts)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Tokens.gutter),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: Tokens.space2),
                  child: _AlertRow(alert: a, onChanged: onResolved),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({required this.alert, required this.onChanged});

  final EmergencyAlert alert;
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context) {
    final resolved =
        alert.resolvedAt != null || alert.status.toUpperCase() == 'RESOLVED';
    return Container(
      padding: EdgeInsets.all(Tokens.space3),
      decoration: BoxDecoration(
        color: Tokens.dangerTint,
        borderRadius: BorderRadius.circular(Tokens.radiusSm),
        border: Border.all(color: Tokens.danger.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          AppIcon(Icons2.incidents, size: IconSize.row, color: Tokens.danger),
          SizedBox(width: Tokens.space2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert.type,
                  style: TextStyle(
                    fontFamily: Tokens.fontFamily,
                    fontSize: Tokens.typeSm,
                    fontWeight: FontWeight.w600,
                    color: Tokens.danger,
                  ),
                ),
                Text(
                  [
                    if (alert.flatLabel != null) alert.flatLabel!,
                    if (alert.location != null) alert.location!,
                    if (alert.createdAt != null) Fmt.relative(alert.createdAt),
                  ].join(' · '),
                  style: TextStyle(
                    fontFamily: Tokens.fontFamily,
                    fontSize: Tokens.typeXs,
                    color: Tokens.inkMuted,
                  ),
                ),
                if (alert.message != null) ...[
                  SizedBox(height: 4),
                  Text(
                    alert.message!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: Tokens.fontFamily,
                      fontSize: Tokens.typeXs,
                      height: 1.4,
                      color: Tokens.ink,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (!resolved)
            TextButton(
              onPressed: () async {
                try {
                  await AppServices.instance.admin.updateAlert(
                    alert.id,
                    status: 'RESOLVED',
                  );
                  if (context.mounted) showMessage(context, 'Resolved.');
                  await onChanged();
                } catch (e) {
                  if (context.mounted) showMessage(context, friendlyError(e), error: true);
                }
              },
              child: const Text('Resolve'),
            ),
        ],
      ),
    );
  }
}

class _OverviewHeading extends StatelessWidget {
  const _OverviewHeading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Tokens.gutter, 24, Tokens.gutter, 10),
    child: Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -.4,
      ),
    ),
  );
}

class _Shortcuts extends StatelessWidget {
  const _Shortcuts({
    required this.onMaids,
    required this.onGate,
    required this.onNotices,
    required this.onGuards,
  });

  final VoidCallback onMaids;
  final VoidCallback onGate;
  final VoidCallback onNotices;
  final VoidCallback onGuards;

  @override
  Widget build(BuildContext context) {
    final actions = [
      (Icons2.domesticHelp, 'Daily Help', onMaids),
      (Icons2.gate, 'Gate & visitors', onGate),
      (Icons2.guard, 'Guards', onGuards),
      (Icons2.notices, 'Notices', onNotices),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 10.0;
        final largeText = MediaQuery.textScalerOf(context).scale(14) > 19;
        final columns = constraints.maxWidth >= 520 && !largeText ? 4 : 2;
        final width = (constraints.maxWidth - (columns - 1) * gap) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (icon, label, onTap) in actions)
              SizedBox(
                width: width,
                child: _Shortcut(icon: icon, label: label, onTap: onTap),
              ),
          ],
        );
      },
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: Tokens.surface,
        borderRadius: BorderRadius.circular(Tokens.radiusMd),
        child: InkWell(
          borderRadius: BorderRadius.circular(Tokens.radiusMd),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(Tokens.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Tokens.surfaceAlt,
                    borderRadius: BorderRadius.circular(Tokens.radiusSm),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(9),
                    child: AppIcon(icon, size: 21, color: Tokens.ink),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
