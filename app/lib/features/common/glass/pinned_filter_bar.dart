import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import 'bar_join.dart';
import 'pinned_bar_sliver.dart';
import 'reveal.dart';

export 'pinned_bar_sliver.dart' show PinnedBarRoom;

/// The bar of filters above a list (a search field with the Filter
/// button, a range or week switch) that stays at the top while the list
/// scrolls: it scrolls up with the content above it (a large title)
/// until it meets the page's header, then rests there, and the list runs
/// on beneath it. Clear while nothing is under it, glass with a hairline
/// once the list scrolls under, so it reads as floating over the list.
/// Always there: it does not hide on the way down.
///
/// A sliver: it goes straight into a [CustomScrollView]'s slivers (not in
/// a padding sliver, so its glass spans the width), with [PinnedBarRoom]
/// as the last sliver, so a short list still leaves it pinned. Keep the
/// [child] one row where possible, and its height steady: it must not
/// grow while the lifter types or when filters come on.
class PinnedFilterBar extends StatefulWidget {
  const PinnedFilterBar({
    required this.child,
    this.resetKey,
    this.padding = defaultPadding,
    this.top,
    super.key,
  });

  final Widget child;

  /// What the list shows (the query, the filters); when it changes while
  /// the bar is pinned, the list goes back to its start, just under the
  /// bar, and the bar stays where it is.
  final Object? resetKey;

  final EdgeInsetsGeometry padding;

  /// How far below the top of the scroll view the bar stops; by default
  /// just under the header floating over the page (none in a sheet).
  final double? top;

  static const defaultPadding = EdgeInsets.fromLTRB(16, 8, 16, 8);

  @override
  State<PinnedFilterBar> createState() => _PinnedFilterBarState();
}

class _PinnedFilterBarState extends State<PinnedFilterBar> {
  bool _pinned = false;
  ValueNotifier<bool>? _join;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _join = BarJoin.of(context);
  }

  @override
  void didUpdateWidget(PinnedFilterBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetKey != widget.resetKey && _pinned) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _backToStart());
    }
  }

  @override
  void dispose() {
    final join = _join;
    if (_pinned && join != null) {
      // Not while the tree is torn down: the header rebuilds on it.
      WidgetsBinding.instance.addPostFrameCallback((_) => join.value = false);
    }
    super.dispose();
  }

  void _setPinned(bool pinned) {
    if (!mounted || pinned == _pinned) return;
    setState(() => _pinned = pinned);
    _join?.value = pinned;
  }

  /// Scrolls so the list starts right under the pinned bar.
  void _backToStart() {
    if (!mounted) return;
    final bar = context.findRenderObject();
    final position = Scrollable.maybeOf(context)?.position;
    if (bar is! RenderPinnedBar || position == null || !bar.pinned) return;
    final to = position.pixels + bar.restingTop - bar.top;
    position.jumpTo(
      to.clamp(position.minScrollExtent, position.maxScrollExtent),
    );
  }

  @override
  Widget build(BuildContext context) {
    final top =
        widget.top ??
        MediaQuery.paddingOf(context).top +
            (SlimBarScope.maybeOf(context)?.top ?? 0);
    return PinnedBarSliver(
      top: top,
      onPinned: _setPinned,
      child: Stack(
        children: [
          Positioned.fill(child: GlassBarBackground(scrolledUnder: _pinned)),
          Padding(padding: widget.padding, child: widget.child),
        ],
      ),
    );
  }
}
