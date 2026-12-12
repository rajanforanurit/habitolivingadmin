import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/user.dart';
import 'api_client.dart';
import 'api/admin_api.dart';
import 'api/files_api.dart';
import 'media_service.dart';
import 'api/guard_api.dart';
import 'api/resident_api.dart';
import 'api/society_ops_api.dart';
import 'api/super_admin_api.dart';
import 'call_service.dart';
import 'calls/native_call_ui.dart';
import 'auth_service.dart';
import 'session.dart';
import 'socket_service.dart';

class AppServices {
  AppServices._();

  static final AppServices instance = AppServices._();

  final ApiClient api = ApiClient.instance;
  final AuthService auth = AuthService.instance;
  final Session session = Session();
  final SocketService socket = SocketService.instance;

  late final ResidentApi resident = ResidentApi(api);
  late final GuardApi guard = GuardApi(api);
  late final AdminApi admin = AdminApi(api);
  late final SuperAdminApi superAdmin = SuperAdminApi(api);
  late final SocietyOpsApi ops = SocietyOpsApi(api);
  late final CallService calls = CallService(ops, socket);
  late final FilesApi files = FilesApi(api);
  late final MediaService media = MediaService(files);
  late final NotificationsApi notifications = NotificationsApi(api);
  late final PushTokenApi pushTokens = PushTokenApi(api);

  Future<void> init() async {
    // Listen to the phone's call screen first: an Answer / Decline tapped
    // while the app was closed is delivered as soon as the app starts.
    await NativeCallUi.instance.init();
    await auth.restoreSession();
    if (auth.status.value == AuthStatus.authenticated) {
      attachSession();
    }
  }

  void attachSession() {
    session.update(auth.identity);
    // Keep the socket's token fresh: the server checks it at every handshake.
    api.onAccessToken = socket.refreshToken;
    socket.onAuthError = () async {
      if (await api.refreshAccessToken()) socket.connect(api.accessToken);
    };
    socket.connect(api.accessToken);
    // Incoming calls ring even before the signed-in shell is on screen (the
    // app may have been started in the background by a call).
    calls.attach();
  }

  void detachSession() {
    calls.reset();
    session.clear();
    api.onAccessToken = null;
    socket.onAuthError = null;
    socket.disconnect();
  }

  AuthIdentity? get identity => auth.identity;

  Future<void> guard_(Future<void> Function() body, String label) async {
    try {
      await body();
    } catch (e) {
      debugPrint('$label failed: $e');
    }
  }
}
