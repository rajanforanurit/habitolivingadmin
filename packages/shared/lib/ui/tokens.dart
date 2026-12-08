import 'package:flutter/widgets.dart';

class Tokens {
  Tokens._();

  static Palette _palette = Palette.light;

  static Palette get palette => _palette;

  static void apply(Palette palette) => _palette = palette;

  static Color get background => _palette.background;
  static Color get surface => _palette.surface;
  static Color get surfaceAlt => _palette.surfaceAlt;
  static Color get surfaceSunken => _palette.surfaceSunken;

  static Color get ink => _palette.ink;
  static Color get inkMuted => _palette.inkMuted;
  static Color get inkFaint => _palette.inkFaint;

  static Color get line => _palette.line;
  static Color get lineStrong => _palette.lineStrong;

  static Color get accent => _palette.accent;
  static Color get accentHover => _palette.accentHover;
  static Color get accentPressed => _palette.accentPressed;
  static Color get accentOn => _palette.accentOn;
  static Color get accentTint => _palette.accentTint;

  static Color get positive => _palette.positive;
  static Color get positiveTint => _palette.positiveTint;
  static Color get warning => _palette.warning;
  static Color get warningTint => _palette.warningTint;
  static Color get danger => _palette.danger;
  static Color get dangerTint => _palette.dangerTint;
  static Color get info => _palette.info;
  static Color get infoTint => _palette.infoTint;
  static Color get neutralTag => _palette.neutralTag;
  static Color get neutralTagTint => _palette.neutralTagTint;

  static Color get backgroundDark => Palette.dark.background;
  static Color get surfaceDark => Palette.dark.surface;
  static Color get surfaceAltDark => Palette.dark.surfaceAlt;
  static Color get surfaceSunkenDark => Palette.dark.surfaceSunken;
  static Color get inkDark => Palette.dark.ink;
  static Color get inkMutedDark => Palette.dark.inkMuted;
  static Color get inkFaintDark => Palette.dark.inkFaint;
  static Color get lineDark => Palette.dark.line;
  static Color get lineStrongDark => Palette.dark.lineStrong;
  static Color get accentDark => Palette.dark.accent;
  static Color get accentOnDark => Palette.dark.accentOn;
  static Color get accentTintDark => Palette.dark.accentTint;

  static bool get isDark => identical(_palette, Palette.dark);
  static Color get brand =>
      isDark ? const Color(0xFF92DDB0) : const Color(0xFF10664F);
  static const Color mint = Color(0xFF92DDB0);
  static const Color nav = Color(0xFF14191D);
  static const Color navMuted = Color(0xFFB8BEBD);
  static const double sheetRadius = 26;
  static const List<BoxShadow> paperShadow = [
    BoxShadow(color: Color(0x09000000), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0B000000), blurRadius: 12, offset: Offset(0, 4)),
  ];
  static const List<BoxShadow> floatingShadow = [
    BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 4)),
    BoxShadow(color: Color(0x1F000000), blurRadius: 24, offset: Offset(0, 12)),
  ];

  static const double radiusXs = 6;
  static const double radiusSm = 10;
  static const double radiusMd = 14;
  static const double radiusLg = 18;
  static const double radiusFull = 999;

  static const double space1 = 4;
  static const double space2 = 8;
  static const double space3 = 10;
  static const double space4 = 12;
  static const double space5 = 16;
  static const double space6 = 20;
  static const double space7 = 24;
  static const double space8 = 32;
  static const double space9 = 40;

  static const double gutter = 20;
  static const double gutterWide = 24;

  static const String fontFamily = 'Inter';
  static const String fontFamilyFigure = 'Inter';

  static const String fontMono = 'monospace';

  static const double typeXs = 12;
  static const double typeSm = 13;
  static const double typeBase = 15;
  static const double typeMd = 16;
  static const double typeLg = 20;
  static const double typeXl = 24;
  static const double type2Xl = 26;
  static const double type3Xl = 28;

  static const double controlHeight = 48;
  static const double rowHeight = 56;
  static const double compactRowHeight = 48;
  static const double tabBarHeight = 64;
  static const double navRailWidth = 248;
  static const double bottomNavHeight = 64;

  static const int motionFast = 120;
  static const int motionBase = 200;
  static const int motionSlow = 320;

  static const double breakpointCompact = 600;
  static const double breakpointMedium = 905;
  static const double breakpointExpanded = 1280;
}

class Palette {
  const Palette({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceSunken,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.line,
    required this.lineStrong,
    required this.accent,
    required this.accentHover,
    required this.accentPressed,
    required this.accentOn,
    required this.accentTint,
    required this.positive,
    required this.positiveTint,
    required this.warning,
    required this.warningTint,
    required this.danger,
    required this.dangerTint,
    required this.info,
    required this.infoTint,
    required this.neutralTag,
    required this.neutralTagTint,
  });

  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color surfaceSunken;
  final Color ink;
  final Color inkMuted;
  final Color inkFaint;
  final Color line;
  final Color lineStrong;
  final Color accent;
  final Color accentHover;
  final Color accentPressed;
  final Color accentOn;
  final Color accentTint;
  final Color positive;
  final Color positiveTint;
  final Color warning;
  final Color warningTint;
  final Color danger;
  final Color dangerTint;
  final Color info;
  final Color infoTint;
  final Color neutralTag;
  final Color neutralTagTint;

  static const Palette light = Palette(
    background: Color(0xFFF3F3F3),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFEAEAEA),
    surfaceSunken: Color(0xFFE3E5E4),
    ink: Color(0xFF111313),
    inkMuted: Color(0xFF515654),
    inkFaint: Color(0xFF646865),
    line: Color(0xFFDEDEDE),
    lineStrong: Color(0xFFC6C9C7),
    accent: Color(0xFF14191D),
    accentHover: Color(0xFF303638),
    accentPressed: Color(0xFF111416),
    accentOn: Color(0xFFFFFFFF),
    accentTint: Color(0xFFE4EEE8),
    positive: Color(0xFF1C7A54),
    positiveTint: Color(0xFFE5F3EC),
    warning: Color(0xFF855507),
    warningTint: Color(0xFFFBF0DA),
    danger: Color(0xFFB3261E),
    dangerTint: Color(0xFFFCEBE9),
    info: Color(0xFF27568F),
    infoTint: Color(0xFFE8EFF8),
    neutralTag: Color(0xFF515654),
    neutralTagTint: Color(0xFFE3E5E4),
  );

  static const Palette dark = Palette(
    background: Color(0xFF141617),
    surface: Color(0xFF202324),
    surfaceAlt: Color(0xFF2A2D2E),
    surfaceSunken: Color(0xFF101213),
    ink: Color(0xFFF4F5F4),
    inkMuted: Color(0xFFB4BAB6),
    inkFaint: Color(0xFF9AA29C),
    line: Color(0xFF2A302E),
    lineStrong: Color(0xFF3B423F),
    accent: Color(0xFFE8ECE9),
    accentHover: Color(0xFFFFFFFF),
    accentPressed: Color(0xFFCFD4D0),
    accentOn: Color(0xFF07120E),
    accentTint: Color(0xFF263B32),
    positive: Color(0xFF6FC3A0),
    positiveTint: Color(0xFF16302A),
    warning: Color(0xFFD9A441),
    warningTint: Color(0xFF2E2517),
    danger: Color(0xFFF2837B),
    dangerTint: Color(0xFF351B1A),
    info: Color(0xFF7FB2E8),
    infoTint: Color(0xFF17253A),
    neutralTag: Color(0xFFB4BAB6),
    neutralTagTint: Color(0xFF242A28),
  );
}
