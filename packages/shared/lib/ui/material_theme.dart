import 'package:flutter/material.dart';

import 'tokens.dart';

/// Material theme built from [Tokens], so every stock Material widget
/// (buttons, fields, chips, dialogs, sheets, snack bars, tabs, switches)
/// picks up the same Habito design without per-screen styling.
///
/// Call [Tokens.apply] with the palette first; the theme reads the active palette.
class AppMaterialTheme {
  AppMaterialTheme._();

  static ThemeData build({required bool dark}) {
    final base = dark
        ? ThemeData.dark(useMaterial3: true)
        : ThemeData.light(useMaterial3: true);
    final scheme = ColorScheme(
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: Tokens.accent,
      onPrimary: Tokens.accentOn,
      primaryContainer: Tokens.accentTint,
      onPrimaryContainer: Tokens.ink,
      secondary: Tokens.brand,
      onSecondary: Tokens.ink,
      secondaryContainer: Tokens.accentTint,
      onSecondaryContainer: Tokens.ink,
      tertiary: Tokens.infoTint,
      onTertiary: Tokens.ink,
      error: Tokens.danger,
      onError: const Color(0xFFFFFFFF),
      errorContainer: Tokens.dangerTint,
      onErrorContainer: Tokens.danger,
      surface: Tokens.surface,
      onSurface: Tokens.ink,
      onSurfaceVariant: Tokens.inkMuted,
      surfaceContainerLowest: Tokens.surface,
      surfaceContainerLow: Tokens.surface,
      surfaceContainer: Tokens.surfaceAlt,
      surfaceContainerHigh: Tokens.surfaceAlt,
      surfaceContainerHighest: Tokens.surfaceSunken,
      outline: Tokens.lineStrong,
      outlineVariant: Tokens.line,
      shadow: const Color(0xFF000000),
      inverseSurface: Tokens.ink,
      onInverseSurface: Tokens.surface,
      inversePrimary: Tokens.brand,
      surfaceTint: Colors.transparent,
    );

    TextStyle font(
      double size, {
      FontWeight weight = FontWeight.w400,
      Color? color,
      double? height,
    }) => TextStyle(
      fontFamily: Tokens.fontFamily,
      fontSize: size,
      fontWeight: weight,
      color: color ?? Tokens.ink,
      height: height,
    );

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Tokens.radiusSm),
    );
    const buttonPadding = EdgeInsets.symmetric(horizontal: 20, vertical: 12);
    const buttonMin = Size(48, 48);

    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(Tokens.radiusSm),
      borderSide: BorderSide(color: Tokens.line),
    );

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: Tokens.background,
      canvasColor: Tokens.background,
      dividerColor: Tokens.line,
      splashFactory: InkRipple.splashFactory,
      highlightColor: Tokens.accent.withValues(alpha: 0.06),
      splashColor: Tokens.accent.withValues(alpha: 0.10),
      textTheme: base.textTheme.apply(
        fontFamily: Tokens.fontFamily,
        bodyColor: Tokens.ink,
        displayColor: Tokens.ink,
      ),
      iconTheme: IconThemeData(color: Tokens.inkMuted, size: 22),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Tokens.background,
        foregroundColor: Tokens.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: font(Tokens.typeLg, weight: FontWeight.w600),
        iconTheme: IconThemeData(color: Tokens.ink),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: Tokens.accent,
          foregroundColor: Tokens.accentOn,
          disabledBackgroundColor: Tokens.surfaceSunken,
          disabledForegroundColor: Tokens.inkFaint,
          minimumSize: buttonMin,
          padding: buttonPadding,
          shape: buttonShape,
          elevation: 0,
          textStyle: font(Tokens.typeBase, weight: FontWeight.w600),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Tokens.accent,
          foregroundColor: Tokens.accentOn,
          minimumSize: buttonMin,
          padding: buttonPadding,
          shape: buttonShape,
          elevation: 0,
          textStyle: font(Tokens.typeBase, weight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Tokens.accent,
          side: BorderSide(color: Tokens.lineStrong),
          minimumSize: buttonMin,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: font(Tokens.typeBase, weight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: Tokens.accent,
          shape: buttonShape,
          textStyle: font(Tokens.typeSm, weight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: Tokens.accent,
        foregroundColor: Tokens.accentOn,
        elevation: 2,
        highlightElevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Tokens.radiusMd),
        ),
        extendedTextStyle: font(Tokens.typeBase, weight: FontWeight.w600),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Tokens.surface,
        isDense: false,
        helperMaxLines: 3,
        errorMaxLines: 3,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: font(Tokens.typeBase, color: Tokens.inkFaint),
        labelStyle: font(Tokens.typeBase, color: Tokens.inkMuted),
        floatingLabelStyle: font(
          Tokens.typeSm,
          weight: FontWeight.w600,
          color: Tokens.accent,
        ),
        prefixIconColor: Tokens.inkFaint,
        suffixIconColor: Tokens.inkFaint,
        border: fieldBorder,
        enabledBorder: fieldBorder,
        disabledBorder: fieldBorder,
        focusedBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: Tokens.accent, width: 1.6),
        ),
        errorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: Tokens.danger),
        ),
        focusedErrorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: Tokens.danger, width: 1.6),
        ),
      ),
      cardTheme: CardThemeData(
        color: Tokens.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Tokens.radiusMd),
          side: BorderSide(color: Tokens.line),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Tokens.surface,
        selectedColor: Tokens.accentTint,
        disabledColor: Tokens.surfaceAlt,
        checkmarkColor: Tokens.accent,
        side: BorderSide(color: Tokens.lineStrong),
        labelStyle: font(
          Tokens.typeXs,
          weight: FontWeight.w600,
          color: Tokens.inkMuted,
        ),
        secondaryLabelStyle: font(
          Tokens.typeSm,
          weight: FontWeight.w600,
          color: Tokens.accent,
        ),
        padding: const EdgeInsets.symmetric(horizontal: Tokens.space1),
        labelPadding: const EdgeInsets.symmetric(horizontal: Tokens.space2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Tokens.radiusFull),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Tokens.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Tokens.radiusLg),
        ),
        titleTextStyle: font(Tokens.typeMd, weight: FontWeight.w600),
        contentTextStyle: font(
          Tokens.typeSm,
          color: Tokens.inkMuted,
          height: 1.45,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: Tokens.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: Tokens.surface,
        showDragHandle: false,
        dragHandleColor: Tokens.lineStrong,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(Tokens.sheetRadius),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Tokens.ink,
        contentTextStyle: font(Tokens.typeSm, color: Tokens.surface),
        actionTextColor: Tokens.brand,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Tokens.radiusSm),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: Tokens.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Tokens.radiusSm),
        ),
        textStyle: font(Tokens.typeSm),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: Tokens.accent,
        unselectedLabelColor: Tokens.inkFaint,
        indicatorColor: Tokens.accent,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Tokens.line,
        labelStyle: font(Tokens.typeSm, weight: FontWeight.w600),
        unselectedLabelStyle: font(Tokens.typeSm, weight: FontWeight.w500),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? Tokens.accentOn
              : Tokens.inkFaint,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? Tokens.accent
              : Tokens.surfaceSunken,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? Tokens.accent
              : Tokens.lineStrong,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? Tokens.accent
              : Colors.transparent,
        ),
        checkColor: WidgetStatePropertyAll(Tokens.accentOn),
        side: BorderSide(color: Tokens.lineStrong, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? Tokens.accent
              : Tokens.lineStrong,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: Tokens.accent,
        linearTrackColor: Tokens.accentTint,
        circularTrackColor: Colors.transparent,
        refreshBackgroundColor: Tokens.surface,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: Tokens.inkMuted,
        textColor: Tokens.ink,
        titleTextStyle: font(Tokens.typeBase, weight: FontWeight.w500),
        subtitleTextStyle: font(Tokens.typeSm, color: Tokens.inkFaint),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Tokens.radiusSm),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: Tokens.line,
        thickness: 1,
        space: 1,
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: Tokens.danger,
        textColor: const Color(0xFFFFFFFF),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: Tokens.ink,
          borderRadius: BorderRadius.circular(Tokens.radiusXs),
        ),
        textStyle: font(Tokens.typeXs, color: Tokens.surface),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: Tokens.surface,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: Tokens.accent,
        headerForegroundColor: Tokens.accentOn,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Tokens.radiusLg),
        ),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: Tokens.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Tokens.radiusLg),
        ),
      ),
    );
  }
}
