import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Preferences extends ChangeNotifier {
  Preferences._();
  static final Preferences instance = Preferences._();

  static const _kThemeMode = 'pref.themeMode';
  static const _kPushEnabled = 'pref.pushEnabled';
  static const _kOnboardingSeen = 'pref.onboardingSeen';

  ThemeMode _themeMode = ThemeMode.light;
  bool _pushEnabled = true;
  bool _onboardingSeen = false;
  bool _loaded = false;

  ThemeMode get themeMode => _themeMode;
  bool get pushEnabled => _pushEnabled;
  bool get onboardingSeen => _onboardingSeen;
  bool get loaded => _loaded;

  Future<void> load() async {
    if (_loaded) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      _themeMode = _themeModeFrom(prefs.getString(_kThemeMode));
      _pushEnabled = prefs.getBool(_kPushEnabled) ?? true;
      _onboardingSeen = prefs.getBool(_kOnboardingSeen) ?? false;
    } catch (_) {}
    _loaded = true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _write(_kThemeMode, mode.name);
  }

  Future<void> cycleThemeMode() async {
    final next = switch (_themeMode) {
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
      ThemeMode.system => ThemeMode.light,
    };
    await setThemeMode(next);
  }

  Future<void> setPushEnabled(bool value) async {
    if (_pushEnabled == value) return;
    _pushEnabled = value;
    notifyListeners();
    await _write(_kPushEnabled, value);
  }

  Future<void> setOnboardingSeen(bool value) async {
    if (_onboardingSeen == value) return;
    _onboardingSeen = value;
    notifyListeners();
    await _write(_kOnboardingSeen, value);
  }

  Future<void> _write(String key, Object value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (value is bool) {
        await prefs.setBool(key, value);
      } else {
        await prefs.setString(key, value as String);
      }
    } catch (_) {}
  }

  static ThemeMode _themeModeFrom(String? value) => switch (value) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.light,
  };
}

extension ThemeModeLabel on ThemeMode {
  String get label => switch (this) {
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
    ThemeMode.system => 'System',
  };
}
