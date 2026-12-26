import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';
import '../common/glass/glass.dart';

/// One tab of the [FloatingTabBar].
class FloatingTab {
  const FloatingTab({
    required this.icon,
    required this.label,
    IconData? selectedIcon,
  }) : selectedIcon = selectedIcon ?? icon;

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// The gap under a bar floating at the bottom: on iOS it may reach into
/// the lower part of the home indicator's inset, which only the thin
/// indicator uses; Android keeps its navigation area whole. Never under
/// [FloatingTabBar.minBottomGap].
double floatingBottomGap(double systemInset, TargetPlatform platform) {
  final overlap = platform == TargetPlatform.iOS ? 18.0 : 0.0;
  return math.max(systemInset - overlap, FloatingTabBar.minBottomGap);
}

/// The tab bar: a capsule of glass floating above the bottom edge, the
/// content scrolling on beneath it. The tab one is on is tinted.
class FloatingTabBar extends StatelessWidget {
  const FloatingTabBar({
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final List<FloatingTab> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const double height = 64;
  static const double sideMargin = 16;
  static const double minBottomGap = 12;

  @override
  Widget build(BuildContext context) {
    final gap = floatingBottomGap(
      MediaQuery.paddingOf(context).bottom,
      Theme.of(context).platform,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(sideMargin, 0, sideMargin, gap),
      child: CentredBar(
        child: GlassSurface(
          child: SizedBox(
            height: height,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  for (final (index, tab) in tabs.indexed)
                    Expanded(
                      child: _TabButton(
                        tab: tab,
                        selected: index == selectedIndex,
                        onTap: () => _pick(onSelected, index),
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

void _pick(ValueChanged<int> onSelected, int index) {
  HapticFeedback.selectionClick();
  onSelected(index);
}

/// The tab bar standing on the [SideRail]: the same capsule upright, at
/// the strip's lower end where the thumb is.
class RailTabBar extends StatelessWidget {
  const RailTabBar({
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final List<FloatingTab> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const double width = 58;
  static const double _inset = 4;

  /// Five tabs stand a little closer, so a page still has room for its
  /// buttons above them.
  static double _tabHeight(int tabs) => tabs > 4 ? 52 : 56;

  static double heightFor(int tabs) => tabs * _tabHeight(tabs) + 2 * _inset;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: heightFor(tabs.length),
    child: GlassSurface(
      child: Padding(
        padding: const EdgeInsets.all(_inset),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, tab) in tabs.indexed)
              Expanded(
                child: _TabButton(
                  tab: tab,
                  selected: index == selectedIndex,
                  onTap: () => _pick(onSelected, index),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final FloatingTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final color = selected ? c.acd : c.mu;
    // Labels grow with the text size, but only so far: the bar keeps its
    // height, as iOS keeps its own.
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.25);
    // One node for the screen reader: the tab's name, its selection and
    // the tap of the ink well beneath.
    return MergeSemantics(
      child: Semantics(
        selected: selected,
        button: true,
        label: tab.label,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: ExcludeSemantics(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                decoration: ShapeDecoration(
                  shape: const StadiumBorder(),
                  color: selected ? c.acl : c.acl.withValues(alpha: 0),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      selected ? tab.selectedIcon : tab.icon,
                      color: color,
                      size: 24,
                    ),
                    const SizedBox(height: 2),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          tab.label,
                          maxLines: 1,
                          textScaler: scaler,
                          style: AppText.tab.copyWith(
                            color: color,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
