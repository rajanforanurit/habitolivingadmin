import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'app_services.dart';
import 'auth_service.dart';

typedef PushRouter = void Function(Map<String, dynamic> data);

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Push received in background: ${message.messageId}');
}

class PushService extends ChangeNotifier {
  PushService._();
  static final PushService instance = PushService._();

  bool _available = false;
  bool _initialised = false;
  String? _token;
  PushRouter? _router;

  bool get isAvailable => _available;

  String? get token => _token;

  static const AndroidNotificationChannel _generalChannel =
      AndroidNotificationChannel(
        'habito_general',
        'General alerts',
        description: 'Visitors, deliveries, approvals and society notices.',
        importance: Importance.high,
      );

  static const AndroidNotificationChannel _emergencyChannel =
      AndroidNotificationChannel(
        'habito_emergency',
        'Emergency alerts',
        description:
            'Panic alerts and security incidents. These bypass quiet hours.',
        importance: Importance.max,
      );

  static const AndroidNotificationChannel _paymentChannel =
      AndroidNotificationChannel(
        'habito_payments',
        'Payments and billing',
        description: 'Invoice reminders, receipts and payment status.',
        importance: Importance.high,
      );

  static const AndroidNotificationChannel _chatChannel =
      AndroidNotificationChannel(
        'habito_chat',
        'Messages',
        description: 'Chat messages from staff and admins.',
        importance: Importance.high,
      );

  /// Incoming in-app calls. Must match CALL_CHANNEL in the backend's
  /// call.service.ts. Uses the phone's ringtone; Android fixes a channel's sound
  /// when the channel is first created, hence the versioned id.
  static const AndroidNotificationChannel _callChannel =
      AndroidNotificationChannel(
        'habito_calls_v1',
        'Incoming calls',
        description:
            'Rings when a resident, guard or society admin calls you in the app.',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
        sound: UriAndroidNotificationSound(
          'content://settings/system/ringtone',
        ),
      );

  static const int _callNotificationId = 7301;

  /// Set by CallService: takes incoming-call pushes (tap or foreground) and
  /// returns true when it handled them.
  bool Function(Map<String, dynamic> data)? callPushHandler;

  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  Future<void> init({PushRouter? onMessage}) async {
    if (_initialised) return;
    _initialised = true;
    _router = onMessage;

    try {
      await Firebase.initializeApp();
      _available = true;
    } catch (e) {
      debugPrint('Firebase init failed (push disabled): $e');
      return;
    }

    final messaging = FirebaseMessaging.instance;

    await messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    await _initLocalNotifications();
    await _registerListeners(messaging);
  }

  Future<void> _initLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _local.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload == null || payload.isEmpty) return;
        _handleTap(_decode(payload));
      },
    );

    final android = _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.createNotificationChannel(_generalChannel);
    await android?.createNotificationChannel(_emergencyChannel);
    await android?.createNotificationChannel(_callChannel);
    await android?.createNotificationChannel(_paymentChannel);
    await android?.createNotificationChannel(_chatChannel);
  }

  Future<void> _registerListeners(FirebaseMessaging messaging) async {
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _handleTap(message.data);
    });

    final initial = await messaging.getInitialMessage();
    if (initial != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleTap(initial.data);
      });
    }

    messaging.onTokenRefresh.listen((token) {
      _token = token;
      unawaited(_syncToken(token));
    });
  }

  Future<void> _onForegroundMessage(RemoteMessage message) async {
    final data = message.data;
    // An incoming call is shown by the call screen (which rings through
    // showIncomingCallAlert), not as a plain notification.
    if (data['kind'] == 'incoming_call') {
      callPushHandler?.call(data);
      return;
    }
    final title =
        message.notification?.title ??
        (data['title'] as String?) ??
        'Habito Living';
    final body = message.notification?.body ?? (data['body'] as String?) ?? '';
    await _showLocal(
      title: title,
      body: body,
      data: data,
      channel: _channelFor(data['kind'] as String?),
    );
  }

  Future<String?> enable({bool requestPermission = true}) async {
    if (!_available) return null;
    final messaging = FirebaseMessaging.instance;

    if (requestPermission) {
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );
      final granted =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
      if (!granted) return null;
    }

    if (Platform.isIOS) {
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    }

    final token = await messaging.getToken();
    _token = token;
    if (token != null) await _syncToken(token);
    notifyListeners();
    return token;
  }

  Future<void> registerCurrentToken() async {
    if (!_available) return;
    final messaging = FirebaseMessaging.instance;
    final token = _token ?? await messaging.getToken();
    if (token == null) return;
    _token = token;
    await _syncToken(token);
  }

  Future<void> _syncToken(String token) async {
    if (AppServices.instance.auth.status.value != AuthStatus.authenticated) {
      return;
    }
    try {
      await AppServices.instance.pushTokens.register(
        token: token,
        platform: Platform.isIOS ? 'IOS' : 'ANDROID',
        deviceName: Platform.localHostname,
      );
      debugPrint('Push token registered');
    } catch (e) {
      debugPrint('Push token registration failed: $e');
    }
  }

  Future<void> disable() async {
    notifyListeners();
    if (!_available || _token == null) return;
    try {
      await AppServices.instance.pushTokens.remove(_token!);
    } catch (e) {
      debugPrint('Push token removal failed: $e');
    }
    _token = null;
  }

  /// Rings (insistently, with the ringtone) for an incoming call until
  /// [cancelIncomingCallAlert]; full-screen on a locked phone where allowed.
  Future<void> showIncomingCallAlert({
    required String callId,
    required String title,
    required String body,
  }) async {
    try {
      final androidDetails = AndroidNotificationDetails(
        _callChannel.id,
        _callChannel.name,
        channelDescription: _callChannel.description,
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.call,
        fullScreenIntent: true,
        ongoing: true,
        autoCancel: false,
        playSound: true,
        sound: const UriAndroidNotificationSound(
          'content://settings/system/ringtone',
        ),
        // FLAG_INSISTENT: repeat the sound until the notification is cancelled.
        additionalFlags: Int32List.fromList(const <int>[4]),
        timeoutAfter: 60000,
        icon: '@mipmap/ic_launcher',
      );
      const darwinDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
      );
      await _local.show(
        _callNotificationId,
        title,
        body,
        NotificationDetails(android: androidDetails, iOS: darwinDetails),
        payload: _encode({'kind': 'incoming_call', 'callId': callId}),
      );
    } catch (e) {
      debugPrint('Incoming call alert failed: $e');
    }
  }

  Future<void> cancelIncomingCallAlert() async {
    try {
      await _local.cancel(_callNotificationId);
    } catch (_) {}
  }

  Future<void> _showLocal({
    required String title,
    required String body,
    required Map<String, dynamic> data,
    AndroidNotificationChannel? channel,
  }) async {
    final selected = channel ?? _channelFor(data['kind'] as String?);
    final androidDetails = AndroidNotificationDetails(
      selected.id,
      selected.name,
      channelDescription: selected.description,
      importance: _importance(selected.importance),
      priority: _priority(selected.importance),
      icon: '@mipmap/ic_launcher',
      styleInformation: BigTextStyleInformation(body),
    );
    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    await _local.show(
      data.hashCode,
      title,
      body,
      NotificationDetails(android: androidDetails, iOS: darwinDetails),
      payload: _encode(data),
    );
  }

  static Importance _importance(Importance importance) => importance;

  static Priority _priority(Importance importance) => switch (importance) {
    Importance.max => Priority.max,
    Importance.high => Priority.high,
    _ => Priority.defaultPriority,
  };

  static AndroidNotificationChannel _channelFor(String? kind) {
    return switch ((kind ?? '').toUpperCase()) {
      'EMERGENCY' || 'PANIC' => _emergencyChannel,
      'PAYMENT' => _paymentChannel,
      'CHAT' => _chatChannel,
      _ => _generalChannel,
    };
  }

  void _handleTap(Map<String, dynamic> data) {
    final callHandler = callPushHandler;
    if (callHandler != null && callHandler(data)) return;
    final router = _router;
    if (router == null) return;
    router(data);
  }

  static String _encode(Map<String, dynamic> data) {
    return data.entries.map((e) => '${e.key}=${e.value}').join('&');
  }

  static Map<String, dynamic> _decode(String payload) {
    final out = <String, dynamic>{};
    for (final part in payload.split('&')) {
      final idx = part.indexOf('=');
      if (idx <= 0) continue;
      out[part.substring(0, idx)] = part.substring(idx + 1);
    }
    return out;
  }
}
