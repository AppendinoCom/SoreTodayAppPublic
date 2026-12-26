import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'glass_app_bar.dart';
import 'page_rail.dart';
import 'side_rail.dart';

/// The frame of every page, used instead of a bare [Scaffold]
/// (`page_scaffold_everywhere_test.dart` keeps watch).
///
/// The page lies beside whatever the system keeps at the sides of the
/// window, so nothing of it ends up under a camera. Where the system has a
/// [SideRail] (iPhone Duo closed, or open on its side), the header's way
/// back and its icon buttons stand there, under the clock, and the header
/// keeps the title and any button with words.
class PageScaffold extends StatelessWidget {
  const PageScaffold({
    this.appBar,
    this.body,
    this.bottomNavigationBar,
    this.railButtons = const [],
    this.extendBodyBehindAppBar = false,
    this.extendBody = false,
    super.key,
  });

  final PreferredSizeWidget? appBar;
  final Widget? body;

  /// A bar along the bottom of the whole window; it keeps itself clear of
  /// the sides (a [SafeArea]).
  final Widget? bottomNavigationBar;

  /// Buttons for the rail of a page without a [GlassAppBar]; shown only
  /// where there is a rail.
  final List<Widget> railButtons;
  final bool extendBodyBehindAppBar;

  /// The content runs on beneath the bottom bar, as when the bar floats in
  /// the middle of a wide window; its height is then room to keep.
  final bool extendBody;

  @override
  Widget build(BuildContext context) {
    final rail = SideRail.of(context);
    final bar = appBar;
    final media = MediaQuery.of(context);
    if (rail == null) return _frame(media, bar);

    final room =
        media.size.height - rail.top - rail.bottom - RailTabsRoom.of(context);
    final buttons = [
      if (bar is GlassAppBar) ...[?_leading(context, bar), ...bar.iconActions],
      ...railButtons,
    ];
    final fit = railFit(buttons.length, room);
    return _frame(
      media.copyWith(
        padding: media.padding.copyWith(
          top: math.max(media.padding.top, rail.headroom),
        ),
      ),
      bar is GlassAppBar
          ? bar.besideRail(overflow: buttons.sublist(fit.count))
          : bar,
      buttons: fit.count == 0
          ? null
          : PageRail(
              rail: rail,
              gap: fit.gap,
              buttons: buttons.sublist(0, fit.count),
            ),
    );
  }

  /// Always the same shape, so that opening or closing the phone keeps
  /// the state of the page.
  Widget _frame(
    MediaQueryData media,
    PreferredSizeWidget? bar, {
    PageRail? buttons,
  }) => MediaQuery(
    data: media,
    child: Stack(
      children: [
        Scaffold(
          extendBodyBehindAppBar: extendBodyBehindAppBar,
          extendBody: extendBody,
          appBar: bar == null
              ? null
              : PreferredSize(
                  preferredSize: bar.preferredSize,
                  child: BesideRail(child: bar),
                ),
          body: body == null ? null : BesideRail(child: body!),
          bottomNavigationBar: bottomNavigationBar,
        ),
        ?buttons,
      ],
    ),
  );

  /// What the header would lead with: its own button, or the way back.
  static Widget? _leading(BuildContext context, GlassAppBar bar) =>
      bar.leading != null || !bar.automaticallyImplyLeading
      ? bar.leading
      : wayBackOf(context);
}

/// The button out of the page [context] is in, as an [AppBar] would imply
/// it; `null` on a page there is no way back from.
Widget? wayBackOf(BuildContext context) {
  final route = ModalRoute.of(context);
  if (!(route?.impliesAppBarDismissal ?? false)) return null;
  return route is PageRoute && route.fullscreenDialog
      ? const CloseButton()
      : const BackButton();
}
