import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../icons.dart';
import '../tokens.dart';

class NavDestination {
  const NavDestination({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

class RoleShell extends StatelessWidget {
  const RoleShell({
    super.key,
    required this.destinations,
    required this.index,
    required this.onSelected,
    required this.child,
  });

  final List<NavDestination> destinations;
  final int index;
  final ValueChanged<int> onSelected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.background,
      body: child,
      bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom > 0
          ? null
          : _Bar(
              destinations: destinations,
              index: index,
              onSelected: onSelected,
            ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.destinations,
    required this.index,
    required this.onSelected,
  });

  final List<NavDestination> destinations;
  final int index;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 14),
      child: Center(
        heightFactor: 1,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: destinations.length > 4 ? 380 : 300,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Tokens.isDark ? const Color(0xFF252A2D) : Tokens.nav,
            border: Tokens.isDark
                ? Border.all(color: const Color(0xFF404548))
                : null,
            borderRadius: BorderRadius.circular(Tokens.radiusFull),
            boxShadow: Tokens.floatingShadow,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: Row(
              children: [
                for (var i = 0; i < destinations.length; i++)
                  Expanded(
                    flex: scale > 1.3 && index == i ? 2 : 1,
                    child: _Item(
                      destination: destinations[i],
                      selected: index == i,
                      showLabel: scale <= 1.3 || index == i,
                      onTap: () {
                        if (i != index) {
                          HapticFeedback.selectionClick();
                          onSelected(i);
                        }
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.destination,
    required this.selected,
    required this.showLabel,
    required this.onTap,
  });
  final NavDestination destination;
  final bool selected;
  final bool showLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : Tokens.navMuted;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: Tokens.motionBase);
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: Tooltip(
        message: destination.label,
        excludeFromSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Tokens.radiusFull),
          child: ExcludeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: duration,
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(0xFF383E41)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: AppIcon(
                      selected ? destination.activeIcon : destination.icon,
                      size: 19,
                      color: color,
                    ),
                  ),
                  if (showLabel)
                    Text(
                      destination.label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: Tokens.fontFamily,
                        fontSize: 11,
                        height: 1.35,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: color,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
