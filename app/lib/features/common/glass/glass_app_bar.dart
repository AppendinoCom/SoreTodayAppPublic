import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import 'bar_join.dart';
import 'scrolled_under.dart';

/// The header of every pushed screen: an [AppBar] that floats over the
/// page, clear at rest and glass once content scrolls beneath it. Its
/// [Scaffold] sets `extendBodyBehindAppBar: true` so the content can run
/// under it, and pads its scroll view with `underBars` (see
/// `bar_insets.dart`).
class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GlassAppBar({
    this.leading,
    this.automaticallyImplyLeading = true,
    this.title,
    this.trailing,
    this.actions,
    this.bottom,
    this.centerTitle,
    super.key,
  });

  final Widget? leading;
  final bool automaticallyImplyLeading;
  final Widget? title;

  /// What the header says at its end, before the actions; it stays in the
  /// header where a side rail takes those.
  final Widget? trailing;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final bool? centerTitle;

  /// The buttons that are only an icon, which a side rail can take. A
  /// button with words stays in the header.
  List<Widget> get iconActions => [
    for (final action in actions ?? const <Widget>[])
      if (action is! ButtonStyleButton && action is! SizedBox) action,
  ];

  /// This header without what stands on the side rail: its title, the
  /// buttons with words and those the rail had no room for ([overflow]).
  GlassAppBar besideRail({List<Widget> overflow = const []}) => GlassAppBar(
    automaticallyImplyLeading: false,
    title: title,
    trailing: trailing,
    actions: [
      ...overflow,
      for (final action in actions ?? const <Widget>[])
        if (action is ButtonStyleButton) action,
    ],
    bottom: bottom,
    centerTitle: centerTitle,
  );

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) => AppBar(
    leading: leading,
    automaticallyImplyLeading: automaticallyImplyLeading,
    title: title,
    actions: trailing == null && (actions?.isEmpty ?? true)
        ? null
        : [?trailing, ...?actions],
    bottom: bottom,
    centerTitle: centerTitle,
    backgroundColor: Colors.transparent,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    // See-through: the status bar icons follow the theme, not a guess
    // from the bar's own colour.
    systemOverlayStyle: systemBarStyleOf(Theme.of(context).brightness),
    flexibleSpace: ScrolledUnderBuilder(
      builder: (context, under) => HeaderGlass(scrolledUnder: under),
    ),
  );
}
