import 'package:material_ui/material_ui.dart';

import '../screens/emergency_screen.dart';
import '../screens/notifications_inbox_screen.dart';
import '../screens/settings_screen.dart';

typedef RouteHandler = Widget Function(Map<String, dynamic> data);

class NotificationRouter {
  NotificationRouter._();

  static final Map<String, RouteHandler> _handlers = {};
  static final List<Registration> _registrations = [];

  static final Map<String, int> _tabSections = {};

  static Registration register(
    Map<String, RouteHandler> routes, {
    Map<String, int> tabSections = const {},
  }) {
    final owned = <String>[];
    routes.forEach((prefix, handler) {
      _handlers[prefix] = handler;
      owned.add(prefix);
    });
    final ownedTabs = <String, int>{};
    tabSections.forEach((section, tab) {
      _tabSections[section] = tab;
      ownedTabs[section] = tab;
    });
    final registration = Registration._(owned, ownedTabs);
    for (final entry in routes.entries) {
      registration._ownedHandlers[entry.key] = entry.value;
    }
    registration._ownedTabs.addAll(tabSections);
    _registrations.add(registration);
    return registration;
  }

  static Future<bool> open(
    BuildContext context,
    Map<String, dynamic> data,
  ) async {
    final route = asRoute(data);
    if (route == null) return false;

    final section = _sectionOf(route);
    if (section != null) {
      final tab = _tabSections[section];
      if (tab != null) {
        requestTab(tab);
        return true;
      }
      final handler = _handlers[section];
      if (handler != null) {
        await Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => handler(data)));
        return true;
      }
    }

    final shared = _shared(context, section);
    if (shared != null) {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => shared));
      return true;
    }

    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const NotificationsInboxScreen()));
    return false;
  }

  static String? asRoute(Map<String, dynamic> data) {
    final route = data['route'] ?? data['link'] ?? data['deeplink'];
    if (route is! String) return null;
    final trimmed = route.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static String? _sectionOf(String route) {
    var path = route.replaceFirst(RegExp(r'^https?://[^/]+'), '');
    path = path.replaceFirst(RegExp(r'^/'), '');
    path = path.split('?').first;
    final parts = path.split('/').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return null;

    const rolePrefixes = {'user', 'guard', 'admin', 'super', 'resident', 'app'};
    if (rolePrefixes.contains(parts.first) && parts.length > 1) {
      parts.removeAt(0);
    }
    return parts.first;
  }

  static Widget? _shared(BuildContext context, String? section) {
    switch (section) {
      case 'notifications':
      case 'inbox':
        return const NotificationsInboxScreen();
      case 'settings':
      case 'preferences':
        return const SettingsScreen();
      case 'emergency':
      case 'panic':
      case 'sos':
        return const EmergencyScreen();
      default:
        return null;
    }
  }

  static bool handles(String section) => _handlers.containsKey(section);

  static final ValueNotifier<int> tabRequest = ValueNotifier<int>(-1);

  static void requestTab(int index) => tabRequest.value = index;

  static void clearTabRequest() => tabRequest.value = -1;
}

class Registration {
  Registration._(this._owned, this._ownedTabs);
  final List<String> _owned;
  final Map<String, int> _ownedTabs;

  void dispose() {
    if (!NotificationRouter._registrations.remove(this)) return;
    for (final key in _owned) {
      if (identical(NotificationRouter._handlers[key], _ownedHandlers[key])) {
        NotificationRouter._handlers.remove(key);
      }
    }
    for (final entry in _ownedTabs.entries) {
      if (NotificationRouter._tabSections[entry.key] == entry.value) {
        NotificationRouter._tabSections.remove(entry.key);
      }
    }
    _ownedHandlers.clear();
    _ownedTabs.clear();
  }

  final Map<String, RouteHandler> _ownedHandlers = {};
}
