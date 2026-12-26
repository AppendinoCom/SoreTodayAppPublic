import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A box that scrolls with the content above it until it reaches [top],
/// then stays there while the content beneath scrolls on under it.
/// [onPinned] hears, after the frame, whenever it starts or stops resting
/// at [top]. Only for vertical lists that grow downwards.
class PinnedBarSliver extends SingleChildRenderObjectWidget {
  const PinnedBarSliver({
    required this.top,
    required this.onPinned,
    required Widget super.child,
    super.key,
  });

  /// How far below the top of the scroll view the box stops.
  final double top;
  final ValueChanged<bool> onPinned;

  @override
  RenderPinnedBar createRenderObject(BuildContext context) =>
      RenderPinnedBar(top: top, onPinned: onPinned);

  @override
  void updateRenderObject(BuildContext context, RenderPinnedBar renderObject) {
    renderObject
      ..top = top
      ..onPinned = onPinned;
  }
}

class RenderPinnedBar extends RenderSliver
    with RenderObjectWithChildMixin<RenderBox>, RenderSliverHelpers {
  RenderPinnedBar({required this._top, required this.onPinned});

  double get top => _top;
  double _top;
  set top(double value) {
    if (value == _top) return;
    _top = value;
    markNeedsLayout();
  }

  ValueChanged<bool> onPinned;

  /// Where the box would be without pinning, from the top of the scroll
  /// view; negative once scrolled past.
  double get restingTop => _restingTop;
  double _restingTop = 0;

  /// Whether the box rests at [top] with content able to pass under it.
  bool get pinned => _pinned;
  bool _pinned = false;
  bool _reported = false;

  double _paintOrigin = 0;

  @override
  void performLayout() {
    final constraints = this.constraints;
    assert(constraints.axisDirection == AxisDirection.down);
    final box = child!;
    box.layout(constraints.asBoxConstraints(), parentUsesSize: true);
    final height = box.size.height;
    final scrolled = constraints.scrollOffset;
    _restingTop = scrolled > 0
        ? -scrolled
        : constraints.viewportMainAxisExtent - constraints.remainingPaintExtent;
    _pinned = _restingTop < top;
    _paintOrigin = _pinned ? top - math.max(0, _restingTop) : 0;
    final paintExtent = math.min(
      height,
      math.max(0.0, constraints.remainingPaintExtent - _paintOrigin),
    );
    final layoutExtent = (height - scrolled).clamp(0.0, paintExtent);
    geometry = SliverGeometry(
      scrollExtent: height,
      paintOrigin: _paintOrigin,
      paintExtent: paintExtent,
      layoutExtent: layoutExtent,
      maxPaintExtent: height + top,
      maxScrollObstructionExtent: height + top,
      cacheExtent: layoutExtent > 0
          ? -constraints.cacheOrigin + layoutExtent
          : layoutExtent,
      hasVisualOverflow: true,
    );
    _report();
  }

  void _report() {
    if (_pinned == _reported) return;
    _reported = _pinned;
    final pinned = _pinned;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (attached) onPinned(pinned);
    });
  }

  /// The viewport already places the sliver at its paint origin.
  @override
  double childMainAxisPosition(RenderBox child) => 0;

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      applyPaintTransformForBoxChild(child, transform);

  @override
  bool hitTestChildren(
    SliverHitTestResult result, {
    required double mainAxisPosition,
    required double crossAxisPosition,
  }) =>
      child != null &&
      geometry!.hitTestExtent > 0 &&
      hitTestBoxChild(
        BoxHitTestResult.wrap(result),
        child!,
        mainAxisPosition: mainAxisPosition,
        crossAxisPosition: crossAxisPosition,
      );

  @override
  void paint(PaintingContext context, Offset offset) {
    final box = child;
    if (box == null || geometry!.paintExtent <= 0) return;
    context.paintChild(box, offset);
  }

  /// A field in the bar taking focus asks to be shown; the bar is on
  /// show whenever it is pinned, so the list must not scroll for it.
  @override
  void showOnScreen({
    RenderObject? descendant,
    Rect? rect,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
  }) {
    final shown =
        geometry != null && geometry!.paintExtent >= (child?.size.height ?? 0);
    if (shown) return;
    super.showOnScreen(
      descendant: descendant,
      rect: rect,
      duration: duration,
      curve: curve,
    );
  }
}

/// Room at the end of a list with a [PinnedBarSliver] earlier in the same
/// scroll view, so the bar can stay pinned however short the list gets
/// (a search that finds two rows does not drop it back down). Goes
/// straight in the scroll view's slivers, after the bar.
class PinnedBarRoom extends LeafRenderObjectWidget {
  const PinnedBarRoom({super.key});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBarRoom();
}

class _RenderBarRoom extends RenderSliver {
  RenderPinnedBar? _bar() {
    final viewport = parent;
    if (viewport is! RenderViewportBase) return null;
    var sliver = viewport.childBefore(this);
    while (sliver != null && sliver is! RenderPinnedBar) {
      sliver = viewport.childBefore(sliver);
    }
    return sliver as RenderPinnedBar?;
  }

  @override
  void performLayout() {
    final bar = _bar();
    final barStart = bar?.constraints.precedingScrollExtent;
    final extent = bar == null || barStart == null
        ? 0.0
        : math.max(
            0.0,
            barStart -
                bar.top +
                constraints.viewportMainAxisExtent -
                constraints.precedingScrollExtent,
          );
    final paintExtent = calculatePaintOffset(constraints, from: 0, to: extent);
    geometry = SliverGeometry(
      scrollExtent: extent,
      paintExtent: paintExtent,
      maxPaintExtent: extent,
      cacheExtent: calculateCacheOffset(constraints, from: 0, to: extent),
    );
  }
}
