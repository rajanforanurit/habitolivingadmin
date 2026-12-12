import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../spacing.dart';
import '../tokens.dart';

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final heading = Text(
      text,
      style: TextStyle(
        fontFamily: Tokens.fontFamily,
        fontSize: 18,
        letterSpacing: -.5,
        height: 1.25,
        fontWeight: FontWeight.w600,
        color: Tokens.ink,
      ),
    );
    if (trailing == null) return heading;
    if (MediaQuery.textScalerOf(context).scale(14) > 20) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [heading, trailing!],
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          Expanded(child: heading),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth * .52),
            child: trailing!,
          ),
        ],
      ),
    );
  }
}

/// Compact filter surface within a full-height touch target.
class CompactFilterChip extends StatelessWidget {
  const CompactFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: InkWell(
      borderRadius: BorderRadius.circular(Tokens.radiusFull),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Tokens.controlHeight),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? Tokens.accent : Tokens.surface,
              borderRadius: BorderRadius.circular(Tokens.radiusFull),
              border: Border.all(
                color: selected ? Tokens.accent : Tokens.lineStrong,
              ),
            ),
            child: Text.rich(
              TextSpan(
                children: [
                  if (icon case final leading?) ...[
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: AppIcon(
                        leading,
                        size: IconSize.inline,
                        color: selected ? Tokens.accentOn : Tokens.inkMuted,
                      ),
                    ),
                    const TextSpan(text: '  '),
                  ],
                  TextSpan(text: label),
                ],
              ),
              style: TextStyle(
                fontFamily: Tokens.fontFamily,
                fontSize: Tokens.typeXs,
                fontWeight: FontWeight.w600,
                color: selected ? Tokens.accentOn : Tokens.inkMuted,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class DetailRow extends StatelessWidget {
  const DetailRow({
    super.key,
    required this.label,
    required this.value,
    this.onTap,
    this.valueStyle,
    this.icon,
    this.trailing,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;
  final TextStyle? valueStyle;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: kCompactRowPadding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            AppIcon(icon!, size: IconSize.row),
            const SizedBox(width: Tokens.space3),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: Tokens.fontFamily,
                    fontSize: Tokens.typeXs,
                    height: 1.3,
                    color: Tokens.inkFaint,
                  ),
                ),
                SizedBox(height: Tokens.space1),
                Text(
                  value,
                  style:
                      valueStyle ??
                      TextStyle(
                        fontFamily: Tokens.fontFamily,
                        fontSize: Tokens.typeBase,
                        height: 1.4,
                        color: Tokens.ink,
                      ),
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );

    if (onTap == null) return row;
    return InkWell(onTap: onTap, child: row);
  }
}

class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.leading,
    this.trailing,
    this.onTap,
    this.dense = false,
    this.titleStyle,
    this.showChevron = false,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool dense;
  final TextStyle? titleStyle;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final height = dense ? Tokens.compactRowHeight : Tokens.rowHeight;

    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: Row(
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: Tokens.space3),
          ] else if (icon != null) ...[
            AppIcon(icon!, size: IconSize.row),
            const SizedBox(width: Tokens.space3),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style:
                      titleStyle ??
                      TextStyle(
                        fontFamily: Tokens.fontFamily,
                        fontSize: Tokens.typeBase,
                        fontWeight: FontWeight.w500,
                        height: 1.3,
                        color: Tokens.ink,
                      ),
                ),
                if (subtitle != null) ...[
                  SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontFamily: Tokens.fontFamily,
                      fontSize: Tokens.typeSm,
                      height: 1.3,
                      color: Tokens.inkFaint,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: Tokens.space3),
            trailing!,
          ],
          if (showChevron && onTap != null) ...[
            const SizedBox(width: Tokens.space2),
            const AppIcon(Icons2.forward, size: IconSize.inline),
          ],
        ],
      ),
    );

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: content,
      ),
    );
  }
}

class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.label,
    required this.value,
    this.hint,
    this.tone,
    this.onTap,
    this.compact = false,
  });

  final String label;
  final String value;
  final String? hint;

  final Color? tone;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Tokens.radiusMd),
      child: Padding(
        padding: EdgeInsets.all(compact ? Tokens.space3 : Tokens.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: Tokens.fontFamily,
                fontSize: Tokens.typeXs,
                height: 1.3,
                color: Tokens.inkFaint,
              ),
            ),
            SizedBox(height: Tokens.space2),
            Text(
              value,
              style: TextStyle(
                fontFamily: Tokens.fontFamilyFigure,
                fontSize: compact ? Tokens.typeLg : Tokens.typeXl,
                height: 1.1,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.4,
                color: tone ?? Tokens.ink,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (hint != null) ...[
              SizedBox(height: Tokens.space1),
              Text(
                hint!,
                style: TextStyle(
                  fontFamily: Tokens.fontFamily,
                  fontSize: Tokens.typeXs,
                  height: 1.3,
                  color: Tokens.inkFaint,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = kCardPadding,
    this.color,
    this.radius = Tokens.radiusMd,
    this.onTap,
    this.margin = EdgeInsets.zero,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final double radius;
  final VoidCallback? onTap;

  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final panel = Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Tokens.surface,
        boxShadow: Tokens.paperShadow,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
    if (onTap == null) return panel;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(radius),
      child: panel,
    );
  }
}

class Hairline extends StatelessWidget {
  const Hairline({super.key, this.indent = 0, this.thickness = 1});

  final double indent;
  final double thickness;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(left: indent),
      height: thickness,
      color: Tokens.line,
    );
  }
}

class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    super.key,
    required this.name,
    this.size = 40,
    this.tone,
    this.imageProvider,
  });

  final String name;
  final double size;

  final Color? tone;

  final ImageProvider? imageProvider;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    if (imageProvider != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(size),
        child: Image(
          image: imageProvider!,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tone ?? Tokens.accentTint,
        shape: BoxShape.circle,
      ),
      child: Text(
        _initials,
        style: TextStyle(
          fontFamily: Tokens.fontFamily,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w600,
          color: tone == null ? Tokens.accent : Tokens.accentOn,
        ),
      ),
    );
  }
}

class VGap extends StatelessWidget {
  const VGap(this.height, {super.key});
  final double height;
  @override
  Widget build(BuildContext context) => SizedBox(height: height);
}

class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged});

  final bool value;

  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final active = value && enabled;

    return Semantics(
      toggled: value,
      enabled: enabled,
      child: InkWell(
        borderRadius: BorderRadius.circular(Tokens.radiusFull),
        onTap: enabled ? () => onChanged!(!value) : null,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: Tokens.motionFast),
              curve: Curves.easeOut,
              width: 36,
              height: 22,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: active
                    ? Tokens.brand
                    : (value ? Tokens.lineStrong : Tokens.surfaceSunken),
                borderRadius: BorderRadius.circular(Tokens.radiusFull),
                border: Border.all(
                  color: active
                      ? Tokens.brand
                      : (enabled ? Tokens.lineStrong : Tokens.line),
                ),
              ),
              child: AnimatedAlign(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: Tokens.motionFast),
                curve: Curves.easeOut,
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: active
                        ? Tokens.accentOn
                        : (enabled ? Tokens.inkFaint : Tokens.lineStrong),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

InputDecoration appFieldDecoration({
  String? label,
  String? hint,
  bool multiline = false,
}) => InputDecoration(
  labelText: label,
  floatingLabelBehavior: FloatingLabelBehavior.always,
  hintText: hint,
  alignLabelWithHint: multiline,
  filled: true,
  fillColor: Tokens.surface,
  contentPadding: EdgeInsets.symmetric(
    horizontal: Tokens.space4,
    vertical: Tokens.space4,
  ),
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
    borderSide: BorderSide(color: Tokens.accent, width: 1.5),
  ),
  errorBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(Tokens.radiusMd),
    borderSide: BorderSide(color: Tokens.danger),
  ),
  focusedErrorBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(Tokens.radiusMd),
    borderSide: BorderSide(color: Tokens.danger, width: 1.5),
  ),
);
