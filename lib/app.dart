import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'package:habitoliving_shared/models/user.dart';
import 'package:habitoliving_shared/services/api_client.dart';
import 'package:habitoliving_shared/services/app_services.dart';
import 'package:habitoliving_shared/services/auth_service.dart';
import 'package:habitoliving_shared/services/preferences.dart';
import 'services/notification_router.dart';
import 'package:habitoliving_shared/services/push_service.dart';
import 'package:habitoliving_shared/services/session.dart';
import 'package:habitoliving_shared/ui/tokens.dart';
import 'package:habitoliving_shared/ui/typography.dart';
import 'screens/auth_gate.dart';

class HabitoApp extends StatefulWidget {
  const HabitoApp({super.key});

  @override
  State<HabitoApp> createState() => _HabitoAppState();
}

class _HabitoAppState extends State<HabitoApp> {
  GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  bool? _navDark;

  @override
  void initState() {
    super.initState();
    _registerPushRouting();
    _bootstrap();
  }

  void _registerPushRouting() {
    NavigationBus.instance.register((data) {
      final context = _navigatorKey.currentContext;
      if (context == null) return;
      NotificationRouter.open(context, data);
    });
  }

  Future<void> _bootstrap() async {
    await Preferences.instance.load();
    if (mounted) setState(() {});

    await AppServices.instance.auth.restoreSession();

    if (!mounted) return;

    await PushService.instance.init(onMessage: _onPushTap);
    if (Preferences.instance.pushEnabled) {
      await PushService.instance.registerCurrentToken();
    }

    if (AppServices.instance.auth.status.value == AuthStatus.authenticated) {
      AppServices.instance.attachSession();
    }
    if (mounted) setState(() {});
  }

  void _onPushTap(Map<String, dynamic> data) {
    if (AppServices.instance.auth.status.value != AuthStatus.authenticated) {
      return;
    }
    NavigationBus.instance.open(data);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Preferences.instance,
      builder: (context, _) => _build(context),
    );
  }

  Widget _build(BuildContext context) {
    final brightness = MediaQuery.platformBrightnessOf(context);
    final mode = Preferences.instance.themeMode;
    final isDark =
        mode == ThemeMode.dark ||
        (mode == ThemeMode.system && brightness == Brightness.dark);

    if (_navDark != isDark) {
      _navDark = isDark;
      _navigatorKey = GlobalKey<NavigatorState>();
      Tokens.apply(isDark ? Palette.dark : Palette.light);
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: Tokens.background,
        systemNavigationBarIconBrightness: isDark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: MaterialApp(
        key: ValueKey(isDark),
        navigatorKey: _navigatorKey,
        title: 'Habito Living',
        debugShowCheckedModeBanner: false,
        theme: _materialTheme(isDark),
        home: AppTextStylesScope(
          styles: isDark ? AppTextStyles.dark() : AppTextStyles.light(),
          child: const AuthGate(),
        ),
        builder: (context, child) {
          final media = MediaQuery.of(context);
          final clamped = media.copyWith(
            textScaler: media.textScaler.clamp(
              minScaleFactor: 0.9,
              maxScaleFactor: 1.3,
            ),
          );
          return MediaQuery(
            data: clamped,
            child: child ?? const SizedBox.shrink(),
          );
        },
      ),
    );
  }

  ThemeData _materialTheme(bool isDark) {
    final base = isDark ? ThemeData.dark() : ThemeData.light();
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Tokens.radiusMd),
    );
    return base.copyWith(
      extensions: [isDark ? AppTextStyles.dark() : AppTextStyles.light()],
      textTheme: base.textTheme.apply(
        fontFamily: Tokens.fontFamily,
        bodyColor: Tokens.ink,
        displayColor: Tokens.ink,
      ),
      scaffoldBackgroundColor: isDark
          ? Tokens.backgroundDark
          : Tokens.background,
      colorScheme: base.colorScheme.copyWith(
        primary: isDark ? Tokens.accentDark : Tokens.accent,
        onPrimary: Tokens.accentOn,
        onSurface: Tokens.ink,
        surface: Tokens.surface,
        onSurfaceVariant: Tokens.inkMuted,
        surfaceContainerHighest: Tokens.surfaceAlt,
        outline: Tokens.lineStrong,
        outlineVariant: Tokens.line,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Tokens.background,
        foregroundColor: Tokens.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: Tokens.accentOn,
          backgroundColor: Tokens.accent,
          textStyle: AppTextStyles.light().button,
          shape: const StadiumBorder(),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: Tokens.accent,
        foregroundColor: Tokens.accentOn,
        elevation: 2,
        shape: const StadiumBorder(),
        extendedTextStyle: AppTextStyles.light().button,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: Tokens.brand,
        linearTrackColor: Tokens.surfaceAlt,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: Tokens.ink,
          minimumSize: const Size(48, 48),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Tokens.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Tokens.radiusMd),
          borderSide: BorderSide(color: Tokens.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Tokens.radiusMd),
          borderSide: BorderSide(color: Tokens.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Tokens.radiusMd),
          borderSide: BorderSide(color: Tokens.brand, width: 1.5),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: Tokens.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(Tokens.sheetRadius),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Tokens.surface,
        shape: shape,
      ),
      splashFactory: InkRipple.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}

class NavigationBus {
  NavigationBus._();
  static final NavigationBus instance = NavigationBus._();

  void Function(Map<String, dynamic> data)? _handler;

  void register(void Function(Map<String, dynamic> data) handler) =>
      _handler = handler;

  void open(Map<String, dynamic> data) => _handler?.call(data);
}

void showMessage(BuildContext context, String message, {bool error = false}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        message,
        style: TextStyle(
          fontFamily: Tokens.fontFamily,
          fontSize: 14,
          color: Tokens.ink,
        ),
      ),
      backgroundColor: error ? Tokens.dangerTint : Tokens.surface,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Tokens.radiusMd),
        side: BorderSide(color: Tokens.line),
      ),
      margin: const EdgeInsets.all(Tokens.space4),
    ),
  );
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Cancel',
  bool destructive = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: Tokens.surface,
      title: Text(
        title,
        style: TextStyle(
          fontFamily: Tokens.fontFamily,
          fontSize: Tokens.typeMd,
          fontWeight: FontWeight.w600,
          color: Tokens.ink,
        ),
      ),
      content: Text(
        message,
        style: TextStyle(
          fontFamily: Tokens.fontFamily,
          fontSize: Tokens.typeSm,
          height: 1.45,
          color: Tokens.inkMuted,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: destructive ? Tokens.danger : Tokens.accent,
            foregroundColor: destructive
                ? (Tokens.isDark ? Colors.black : Colors.white)
                : Tokens.accentOn,
          ),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

AuthIdentity? currentIdentity() => AppServices.instance.identity;

Session get session => AppServices.instance.session;

ApiClient get api => AppServices.instance.api;
