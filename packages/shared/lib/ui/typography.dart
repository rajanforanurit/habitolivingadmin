import 'package:flutter/widgets.dart';

import 'tokens.dart';

@immutable
class AppTextStyles {
  const AppTextStyles({
    required this.display,
    required this.title,
    required this.figure,
    required this.figureLarge,
    required this.caption,
    required this.label,
    required this.sectionLabel,
    required this.button,
    required this.navLabel,
    required this.mono,
  });

  final TextStyle display;

  final TextStyle title;

  final TextStyle figure;

  final TextStyle figureLarge;

  final TextStyle caption;

  final TextStyle label;

  final TextStyle sectionLabel;

  final TextStyle button;

  final TextStyle navLabel;

  final TextStyle mono;

  static final String _sans = Tokens.fontFamily;
  static final String _figure = Tokens.fontFamilyFigure;

  static AppTextStyles of(BuildContext context) {
    final provided = context
        .dependOnInheritedWidgetOfExactType<_AppTextStylesScope>();
    return provided?.styles ?? light();
  }

  static AppTextStyles light() {
    final sans = TextStyle(fontFamily: _sans, color: Tokens.ink);
    return AppTextStyles(
      display: sans.copyWith(
        fontFamily: _figure,
        fontSize: Tokens.type3Xl,
        height: 1.1,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
      ),
      title: sans.copyWith(
        fontFamily: _figure,
        fontSize: Tokens.type2Xl,
        height: 1.2,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
      ),
      figure: sans.copyWith(
        fontFamily: _figure,
        fontSize: Tokens.typeBase,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      figureLarge: sans.copyWith(
        fontFamily: _figure,
        fontSize: Tokens.type2Xl,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
      ),
      caption: sans.copyWith(
        fontSize: Tokens.typeXs,
        height: 1.35,
        color: Tokens.inkFaint,
      ),
      label: sans.copyWith(
        fontSize: Tokens.typeSm,
        height: 1.3,
        fontWeight: FontWeight.w500,
        color: Tokens.inkMuted,
      ),
      sectionLabel: sans.copyWith(
        fontSize: Tokens.typeXs,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: Tokens.inkFaint,
      ),
      button: sans.copyWith(
        fontSize: Tokens.typeBase,
        height: 1.2,
        fontWeight: FontWeight.w500,
      ),
      navLabel: sans.copyWith(
        fontSize: Tokens.typeXs,
        height: 1.2,
        fontWeight: FontWeight.w500,
      ),
      mono: sans.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
    );
  }

  static AppTextStyles dark() {
    final base = light();
    final ink = Tokens.inkDark;
    return AppTextStyles(
      display: base.display.copyWith(color: ink),
      title: base.title.copyWith(color: ink),
      figure: base.figure.copyWith(color: ink),
      figureLarge: base.figureLarge.copyWith(color: ink),
      caption: base.caption.copyWith(color: Tokens.inkFaintDark),
      label: base.label.copyWith(color: Tokens.inkMutedDark),
      sectionLabel: base.sectionLabel.copyWith(color: Tokens.inkFaintDark),
      button: base.button.copyWith(color: ink),
      navLabel: base.navLabel.copyWith(color: ink),
      mono: base.mono.copyWith(color: ink),
    );
  }
}

class AppTextStylesScope extends InheritedWidget {
  const AppTextStylesScope({
    super.key,
    required this.styles,
    required super.child,
  });

  final AppTextStyles styles;

  @override
  bool updateShouldNotify(AppTextStylesScope old) => old.styles != styles;
}

class _AppTextStylesScope extends InheritedWidget {
  const _AppTextStylesScope({required this.styles, required super.child});
  final AppTextStyles styles;
  @override
  bool updateShouldNotify(_AppTextStylesScope old) => old.styles != styles;
}
