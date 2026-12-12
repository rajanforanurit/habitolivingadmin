import 'package:material_ui/material_ui.dart';

import 'package:habitoliving_shared/models/json.dart';
import 'package:habitoliving_shared/services/app_services.dart';
import 'package:habitoliving_shared/ui/icons.dart';
import 'package:habitoliving_shared/ui/tokens.dart';
import 'package:habitoliving_shared/ui/widgets/app_scaffold.dart';
import 'package:habitoliving_shared/ui/widgets/primitives.dart';
import '../widgets/future_body.dart';
import 'super_society_create_screen.dart';

class SuperOverviewTab extends StatelessWidget {
  const SuperOverviewTab({
    super.key,
    required this.onViewSocieties,
    required this.onSocietyCreated,
  });

  final VoidCallback onViewSocieties;
  final VoidCallback onSocietyCreated;

  Future<Map<String, dynamic>> _load() =>
      AppServices.instance.superAdmin.dashboard();

  @override
  Widget build(BuildContext context) => AppScaffold(
    title: 'Platform overview',
    showBack: false,
    fillBody: true,
    body: FutureBody<Map<String, dynamic>>(
      load: _load,
      refreshOn: const ['society:updated'],
      builder: (context, data, reload) {
        final societies = asMap(data['societies']);
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: Tokens.space8),
          children: [
            Panel(
              padding: const EdgeInsets.all(Tokens.space5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      AppIcon(Icons2.societies, color: Tokens.brand),
                      const SizedBox(width: Tokens.space2),
                      const Expanded(child: SectionLabel('Societies')),
                    ],
                  ),
                  const SizedBox(height: Tokens.space3),
                  Text(
                    '${asInt(societies['total'])}',
                    style: TextStyle(
                      fontSize: Tokens.type3Xl,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -1,
                      color: Tokens.ink,
                    ),
                  ),
                  Wrap(
                    spacing: Tokens.space3,
                    children: [
                      Text(
                        '${asInt(societies['active'])} active',
                        style: TextStyle(color: Tokens.positive),
                      ),
                      Text(
                        '${asInt(societies['inactive'])} inactive',
                        style: TextStyle(color: Tokens.inkMuted),
                      ),
                    ],
                  ),
                  const SizedBox(height: Tokens.space4),
                  FilledButton.icon(
                    icon: const Icon(Icons2.add, size: 18),
                    label: const Text('New society'),
                    onPressed: () async {
                      final created = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => const SuperSocietyCreateScreen(),
                        ),
                      );
                      if (created != true || !context.mounted) return;
                      onSocietyCreated();
                      reload();
                    },
                  ),
                  TextButton(
                    onPressed: onViewSocieties,
                    child: const Text('View all societies'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Tokens.space7),
            const SectionLabel('People'),
            const SizedBox(height: Tokens.space2),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: MetricTile(
                    label: 'Residents',
                    value: '${asInt(data['residents'])}',
                  ),
                ),
                const SizedBox(width: Tokens.space2),
                Expanded(
                  child: MetricTile(
                    label: 'Guards',
                    value: '${asInt(data['guards'])}',
                  ),
                ),
                const SizedBox(width: Tokens.space2),
                Expanded(
                  child: MetricTile(
                    label: 'Admins',
                    value: '${asInt(data['admins'])}',
                  ),
                ),
              ],
            ),
          ],
        );
      },
    ),
  );
}
