import 'package:material_ui/material_ui.dart';

import 'package:habitoliving_shared/services/api_client.dart';
import 'package:habitoliving_shared/ui/widgets/app_scaffold.dart';
import 'package:habitoliving_shared/models/resident.dart';
import 'package:habitoliving_shared/services/app_services.dart';
import 'package:habitoliving_shared/services/format.dart';
import 'package:habitoliving_shared/ui/icons.dart';
import 'package:habitoliving_shared/ui/tokens.dart';
import 'package:habitoliving_shared/ui/widgets/primitives.dart';
import 'package:habitoliving_shared/ui/widgets/status.dart';
import 'widgets/paged_list.dart';

/// Lists items reported missing or handed in at the gate.
class LostFoundScreen extends StatefulWidget {
  const LostFoundScreen({super.key});

  @override
  State<LostFoundScreen> createState() => _LostFoundScreenState();
}

class _LostFoundScreenState extends State<LostFoundScreen> {
  String? _kind;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Lost and found',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: Tokens.space3),
            child: Wrap(
              spacing: Tokens.space2,
              children: [
                CompactFilterChip(
                  label: 'All',
                  selected: _kind == null,
                  onTap: () => setState(() => _kind = null),
                ),
                CompactFilterChip(
                  label: 'Lost',
                  selected: _kind == 'LOST',
                  onTap: () => setState(() => _kind = 'LOST'),
                ),
                CompactFilterChip(
                  label: 'Found',
                  selected: _kind == 'FOUND',
                  onTap: () => setState(() => _kind = 'FOUND'),
                ),
              ],
            ),
          ),
          Expanded(
            child: PagedList<LostFoundItem>(
              key: ValueKey(_kind),
              fetch: (page) async {
                try {
                  return await AppServices.instance.admin.lostAndFound(
                    page: page,
                    type: _kind,
                  );
                } on ApiException catch (error) {
                  if (error.code != 'ROUTE_NOT_FOUND') rethrow;
                  throw ApiException(
                    'Lost and Found is unavailable on the current server.',
                    statusCode: error.statusCode,
                    code: error.code,
                  );
                }
              },
              emptyTitle: 'Nothing logged',
              emptyMessage:
                  'Items handed in at the gate and things reported '
                  'missing appear here.',
              emptyIcon: Icons2.lostFound,
              itemBuilder: (context, item, _) {
                return ListRow(
                  title: item.title,
                  subtitle: [
                    item.kind,
                    if (item.location != null) item.location!,
                    if (item.createdAt != null) Fmt.relative(item.createdAt),
                  ].join(' · '),
                  icon: Icons2.lostFound,
                  trailing: StatusBadge.forStatus(item.status),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
