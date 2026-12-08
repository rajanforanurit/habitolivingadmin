import 'package:flutter/material.dart';

import 'tokens.dart';

@immutable
class AppTextStyles extends ThemeExtension<AppTextStyles> {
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
    return Theme.of(context).extension<AppTextStyles>() ?? light();
  }

  @override
  AppTextStyles copyWith({
    TextStyle? display,
    TextStyle? title,
    TextStyle? figure,
    TextStyle? figureLarge,
    TextStyle? caption,
    TextStyle? label,
    TextStyle? sectionLabel,
    TextStyle? button,
    TextStyle? navLabel,
    TextStyle? mono,
  }) => AppTextStyles(
    display: display ?? this.display,
    title: title ?? this.title,
    figure: figure ?? this.figure,
    figureLarge: figureLarge ?? this.figureLarge,
    caption: caption ?? this.caption,
    label: label ?? this.label,
    sectionLabel: sectionLabel ?? this.sectionLabel,
    button: button ?? this.button,
    navLabel: navLabel ?? this.navLabel,
    mono: mono ?? this.mono,
  );

  @override
  AppTextStyles lerp(AppTextStyles? other, double t) {
    if (other == null) return this;
    return AppTextStyles(
      display: TextStyle.lerp(display, other.display, t)!,
      title: TextStyle.lerp(title, other.title, t)!,
      figure: TextStyle.lerp(figure, other.figure, t)!,
      figureLarge: TextStyle.lerp(figureLarge, other.figureLarge, t)!,
      caption: TextStyle.lerp(caption, other.caption, t)!,
      label: TextStyle.lerp(label, other.label, t)!,
      sectionLabel: TextStyle.lerp(sectionLabel, other.sectionLabel, t)!,
      button: TextStyle.lerp(button, other.button, t)!,
      navLabel: TextStyle.lerp(navLabel, other.navLabel, t)!,
      mono: TextStyle.lerp(mono, other.mono, t)!,
    );
  }

  static AppTextStyles light() {
    final sans = TextStyle(fontFamily: _sans, color: Tokens.ink);
    return AppTextStyles(
      display: sans.copyWith(
        fontFamily: _figure,
        fontSize: Tokens.type3Xl,
        height: 1.1,
        fontWeight: FontWeight.w600,
        letterSpacing: -1.0,
      ),
      title: sans.copyWith(
        fontFamily: _figure,
        fontSize: Tokens.type2Xl,
        height: 1.2,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.8,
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
        letterSpacing: -0.8,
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
