import 'package:material_ui/material_ui.dart';

import 'package:habitoliving_shared/ui/icons.dart';
import 'package:habitoliving_shared/ui/widgets/bottom_nav.dart';
import 'super_more_screen.dart';
import 'super_overview_tab.dart';
import 'super_societies_tab.dart';

class SuperAdminShell extends StatefulWidget {
  const SuperAdminShell({super.key});

  @override
  State<SuperAdminShell> createState() => _SuperAdminShellState();
}

class _SuperAdminShellState extends State<SuperAdminShell> {
  int _index = 0;
  final List<bool> _visited = [true, false, false];

  static const _pages = <Widget>[
    SuperOverviewTab(),
    SuperSocietiesTab(),
    SuperMoreScreen(),
  ];

  static const _destinations = <NavDestination>[
    NavDestination(
      icon: Icons2.monitoring,
      activeIcon: Icons2.monitoring,
      label: 'Overview',
    ),
    NavDestination(
      icon: Icons2.societies,
      activeIcon: Icons2.societies,
      label: 'Societies',
    ),
    NavDestination(icon: Icons2.more, activeIcon: Icons2.more, label: 'More'),
  ];

  void _select(int i) => setState(() {
    _index = i;
    _visited[i] = true;
  });

  @override
  Widget build(BuildContext context) {
    return RoleShell(
      index: _index,
      onSelected: _select,
      destinations: _destinations,
      child: IndexedStack(
        index: _index,
        children: [
          for (var i = 0; i < _pages.length; i++)
            _visited[i] ? _pages[i] : const SizedBox.shrink(),
        ],
      ),
    );
  }
}
