import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import 'bar_join.dart';
import 'page_scaffold.dart';
import 'reveal.dart';
import 'scrolled_under.dart';

/// The frame of a tab's first page, with its header floating over the
/// content in one of two ways:
///
/// * [header]: pinned. The header (title and any controls under it) stays
///   at the top; the content scrolls beneath it, and it turns to glass.
/// * [title] alone: the large title is the first item of the content and
///   scrolls away with it; a slim glass bar over the status bar then shows
///   the title small, as iOS does.
///
/// Either way [body] runs under the bars: its scroll view pads itself with
/// `underBars` (see `bar_insets.dart`).
class TabScaffold extends StatelessWidget {
  const TabScaffold.pinned({
    required Widget this.header,
    required this.body,
    this.railButtons = const [],
    super.key,
  }) : title = null;

  const TabScaffold.collapsing({
    required String this.title,
    required this.body,
    this.railButtons = const [],
    super.key,
  }) : header = null;

  final Widget? header;
  final String? title;
  final Widget body;

  /// The icon buttons of the page where they stand on a side rail
  /// (`SideRail`); the page leaves them out of its own header there.
  final List<Widget> railButtons;

  @override
  Widget build(BuildContext context) {
    final header = this.header;
    if (header != null) {
      return PageScaffold(
        extendBodyBehindAppBar: true,
        appBar: _PinnedHeader(child: header),
        body: body,
        railButtons: railButtons,
      );
    }
    return PageScaffold(
      body: _CollapsingFrame(title: title!, child: body),
      railButtons: railButtons,
    );
  }
}

/// A pinned header in the scaffold's app bar slot, as tall as its content
/// (the scaffold measures it and pads the body by as much).
class _PinnedHeader extends StatelessWidget implements PreferredSizeWidget {
  const _PinnedHeader({required this.child});

  final Widget child;

  /// Only a ceiling: the header takes the height of its content.
  @override
  Size get preferredSize => const Size.fromHeight(640);

  @override
  Widget build(BuildContext context) => ScrolledUnderBuilder(
    builder: (context, under) => Stack(
      children: [
        Positioned.fill(child: HeaderGlass(scrolledUnder: under)),
        SafeArea(bottom: false, child: child),
      ],
    ),
  );
}

/// The content with a slim bar over the status bar that turns to glass
/// once anything scrolls beneath it, and shows the title once the large
/// one has scrolled away.
class _CollapsingFrame extends StatefulWidget {
  const _CollapsingFrame({required this.title, required this.child});

  final String title;
  final Widget child;

  /// How far the content scrolls before the small title shows: about the
  /// large title's height.
  static const titleAfter = 56.0;

  /// The height of the slim bar under the status bar.
  static const barHeight = 44.0;

  @override
  State<_CollapsingFrame> createState() => _CollapsingFrameState();
}

class _CollapsingFrameState extends State<_CollapsingFrame> {
  double _offset = 0;

  bool _onScroll(ScrollNotification notification) {
    if (notification is! ScrollUpdateNotification) return false;
    final offset = scrollOffsetOf(notification);
    if (offset == null) return false;
    final before = _offset;
    // Only crossings matter: no rebuild on every pixel.
    bool crossed(double at) => (before > at) != (offset > at);
    if (crossed(0) || crossed(_CollapsingFrame.titleAfter)) {
      setState(() => _offset = offset);
    } else {
      _offset = offset;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final under = _offset > 0;
    final showTitle = _offset > _CollapsingFrame.titleAfter;
    final top = MediaQuery.paddingOf(context).top;
    final c = context.c;
    final bar = SizedBox(
      height: top + _CollapsingFrame.barHeight,
      child: Stack(
        children: [
          Positioned.fill(child: HeaderGlass(scrolledUnder: under)),
          Positioned.fill(
            top: top,
            child: ExcludeSemantics(
              child: AnimatedOpacity(
                opacity: showTitle ? 1 : 0,
                duration: const Duration(milliseconds: 160),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 56),
                    child: Text(
                      widget.title,
                      key: const Key('tab_inline_title'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textScaler: MediaQuery.textScalerOf(context)
                          .clamp(maxScaleFactor: 1.4),
                      style: AppText.section.copyWith(color: c.tx),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: SlimBarScope(
            extra: const EdgeInsets.only(top: _CollapsingFrame.barHeight),
            child: widget.child,
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          // Clear at rest, the bar lets taps through to the large title's
          // actions; glass, it keeps them from what lies beneath.
          child: IgnorePointer(
            ignoring: !under,
            child: AbsorbPointer(child: bar),
          ),
        ),
      ],
    );
  }
}
