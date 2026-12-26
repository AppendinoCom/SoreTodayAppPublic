import 'package:flutter/widgets.dart';

/// Whether a vertical scroll has moved content up beneath the top edge,
/// as a header over it needs to know. Horizontal scrolls (chips, pages)
/// do not count; nested vertical lists do.
bool? scrolledUnderOf(ScrollNotification notification) {
  if (notification is! ScrollUpdateNotification) return null;
  final metrics = notification.metrics;
  return switch (metrics.axisDirection) {
    AxisDirection.down => metrics.extentBefore > 0,
    AxisDirection.up => metrics.extentAfter > 0,
    _ => null,
  };
}

/// How far a vertical scroll has moved, for a title that appears once the
/// large one is gone.
double? scrollOffsetOf(ScrollNotification notification) {
  final metrics = notification.metrics;
  return metrics.axis == Axis.vertical ? metrics.extentBefore : null;
}

/// Rebuilds [builder] with whether content is scrolled beneath the top:
/// listens to the [ScrollNotificationObserver] of the enclosing scaffold,
/// as an app bar does.
class ScrolledUnderBuilder extends StatefulWidget {
  const ScrolledUnderBuilder({required this.builder, super.key});

  final Widget Function(BuildContext context, bool scrolledUnder) builder;

  @override
  State<ScrolledUnderBuilder> createState() => _ScrolledUnderBuilderState();
}

class _ScrolledUnderBuilderState extends State<ScrolledUnderBuilder> {
  ScrollNotificationObserverState? _observer;
  bool _scrolledUnder = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _observer?.removeListener(_onScroll);
    _observer = ScrollNotificationObserver.maybeOf(context);
    _observer?.addListener(_onScroll);
  }

  @override
  void dispose() {
    _observer?.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll(ScrollNotification notification) {
    final under = scrolledUnderOf(notification);
    if (under == null || under == _scrolledUnder || !mounted) return;
    setState(() => _scrolledUnder = under);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _scrolledUnder);
}
