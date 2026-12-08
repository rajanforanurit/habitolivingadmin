import 'package:material_ui/material_ui.dart';

import '../../services/notification_router.dart';

mixin TabHost<T extends StatefulWidget> on State<T> {
  void onTabRequest(int index);

  int get tabCount => 5;

  void _onTabValue() {
    final requested = NotificationRouter.tabRequest.value;
    if (requested < 0 || requested >= tabCount) return;
    NotificationRouter.clearTabRequest();
    if (!mounted) return;
    onTabRequest(requested);
  }

  void listenForTabRequests() {
    NotificationRouter.tabRequest.addListener(_onTabValue);
  }

  @override
  void dispose() {
    NotificationRouter.tabRequest.removeListener(_onTabValue);
    super.dispose();
  }
}
