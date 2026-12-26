import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The strip down one side of the window that the system keeps for its
/// camera, clock and status, and where the app's bars then stand: iPhone
/// Duo closed, and open on its side. Every other window has none.
///
/// Told from the safe area alone: such a strip takes much more room on one
/// side than on the other, while a phone on its side keeps the same on
/// both. Two apps side by side have theirs on the outer edges, so it may
/// be the left one.
@immutable
class SideRail {
  const SideRail({
    required this.isLeft,
    required this.width,
    required this.top,
    required this.bottom,
    required this.headroom,
  });

  /// The rail of a window of [size] with the safe area [padding].
  static SideRail? fromWindow(Size size, EdgeInsets padding) {
    final lean = padding.right - padding.left;
    if (lean.abs() < _minWidth) return null;
    final isLying = size.width > size.height;
    return SideRail(
      isLeft: lean < 0,
      width: math.max(padding.left, padding.right),
      top: isLying ? _belowClock : _belowCamera,
      bottom: padding.bottom,
      headroom: isLying ? 14 : 8,
    );
  }

  /// The rail of the window, `null` where there is none, and also inside a
  /// page's content, which already lies beside it.
  static SideRail? of(BuildContext context) =>
      fromWindow(MediaQuery.sizeOf(context), MediaQuery.viewPaddingOf(context));

  static const _minWidth = 64.0;

  /// Where the system's own part of the strip ends, measured on iPhone Duo:
  /// closed there is a camera above the clock, open there is none.
  static const _belowCamera = 173.0;
  static const _belowClock = 121.0;

  /// A round button of the rail, and the most room between two of them.
  static const button = 48.0;
  static const gap = 10.0;

  final bool isLeft;
  final double width;

  /// Where the app's part of the strip starts.
  final double top;

  /// Room for the home indicator under it.
  final double bottom;

  /// The least room above a page's content: with the clock beside it the
  /// window has no safe area at the top, and its corners are round.
  final double headroom;

  /// How far from the window's edge a thing of [size] stands so that it is
  /// in line with the system's camera and clock.
  double edgeGap(double size) => width * 4 / 7 - size / 2;
}

/// How much of the rail's lower end the tabs take, for the buttons of a
/// page inside a tab.
class RailTabsRoom extends InheritedWidget {
  const RailTabsRoom({required this.height, required super.child, super.key});

  final double height;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RailTabsRoom>()?.height ?? 0;

  @override
  bool updateShouldNotify(RailTabsRoom oldWidget) => oldWidget.height != height;
}

/// Lays [child] beside whatever the system keeps at the sides of the
/// window (the rail of iPhone Duo, the camera of a phone on its side) and
/// tells it that this narrower area is all there is.
class BesideRail extends StatelessWidget {
  const BesideRail({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final left = media.padding.left, right = media.padding.right;
    return Padding(
      padding: EdgeInsets.only(left: left, right: right),
      child: MediaQuery(
        data: media
            .removePadding(removeLeft: true, removeRight: true)
            .copyWith(
              size: Size(
                math.max(0, media.size.width - left - right),
                media.size.height,
              ),
            ),
        child: PageArea(left: left, right: right, child: child),
      ),
    );
  }
}

/// How far the content of a page stands from the edges of the window, for
/// what must line up with the window itself (the fold in its middle).
class PageArea extends InheritedWidget {
  const PageArea({
    required this.left,
    required this.right,
    required super.child,
    super.key,
  });

  final double left;
  final double right;

  static PageArea? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PageArea>();

  @override
  bool updateShouldNotify(PageArea oldWidget) =>
      oldWidget.left != left || oldWidget.right != right;
}
