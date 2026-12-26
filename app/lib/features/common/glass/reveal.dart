import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Scrolls [target] into the part of its scroll view the floating bars
/// leave clear (the bars publish their room as the scroll view's
/// [MediaQuery] padding). [Scrollable.ensureVisible] counts the whole
/// viewport, so it would park an item beneath the glass header.
///
/// With [alignment] the item goes there: 0 at the top of the clear part,
/// 1 at its bottom. With a [policy] instead it moves only as far as needed
/// to show the item's start ([ScrollPositionAlignmentPolicy.keepVisibleAtStart])
/// or end.
Future<void> revealUnderBars(
  BuildContext target, {
  double alignment = 0,
  ScrollPositionAlignmentPolicy policy = ScrollPositionAlignmentPolicy.explicit,
  Duration duration = Duration.zero,
  Curve curve = Curves.ease,
}) async {
  final scrollable = Scrollable.maybeOf(target, axis: Axis.vertical);
  final object = target.findRenderObject();
  if (scrollable == null || object == null) return;
  final viewport = _verticalViewportOf(object);
  if (viewport == null) return;
  final position = scrollable.position;
  final bars =
      MediaQuery.paddingOf(scrollable.context) +
      (SlimBarScope.maybeOf(scrollable.context) ?? EdgeInsets.zero);
  final top = viewport.getOffsetToReveal(object, 0);
  final height = top.rect.height;
  final clear = position.viewportDimension - bars.top - bars.bottom;
  double at(double a) =>
      top.offset - bars.top - a * (clear - height).clamp(0, double.infinity);
  final double? to = switch (policy) {
    ScrollPositionAlignmentPolicy.explicit => at(alignment),
    ScrollPositionAlignmentPolicy.keepVisibleAtStart =>
      position.pixels > at(0) ? at(0) : null,
    ScrollPositionAlignmentPolicy.keepVisibleAtEnd =>
      position.pixels < at(1) ? at(1) : null,
  };
  if (to == null) return;
  final clamped = to.clamp(position.minScrollExtent, position.maxScrollExtent);
  if (duration == Duration.zero) {
    position.jumpTo(clamped);
  } else {
    await position.animateTo(clamped, duration: duration, curve: curve);
  }
}

/// The nearest viewport above [object] that scrolls vertically, past
/// any row of chips scrolling sideways in between.
RenderAbstractViewport? _verticalViewportOf(RenderObject object) {
  RenderObject? from = object;
  while (from != null) {
    final viewport = RenderAbstractViewport.maybeOf(from);
    if (viewport == null) return null;
    if (viewport is! RenderViewportBase || viewport.axis == Axis.vertical) {
      return viewport;
    }
    from = viewport.parent;
  }
  return null;
}

/// Room a slim bar takes over the content beyond the padding the content
/// already keeps (the collapsing tab header's bar under the status bar).
class SlimBarScope extends InheritedWidget {
  const SlimBarScope({required this.extra, required super.child, super.key});

  final EdgeInsets extra;

  static EdgeInsets? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SlimBarScope>()?.extra;

  @override
  bool updateShouldNotify(SlimBarScope oldWidget) => oldWidget.extra != extra;
}
