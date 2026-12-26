import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';

/// Whether a filter bar of the page is pinned right under its header, so
/// the two read as one sheet of glass: the header then leaves out its
/// hairline and the bar draws one under itself. One per route, so a page
/// pushed on top keeps its own.
abstract final class BarJoin {
  static final _byRoute = Expando<ValueNotifier<bool>>('BarJoin');

  /// The flag of the route [context] is in; `null` outside any route.
  static ValueNotifier<bool>? of(BuildContext context) {
    final route = ModalRoute.of(context);
    if (route == null) return null;
    return _byRoute[route] ??= ValueNotifier(false);
  }
}

/// The glass behind a page's header: [GlassBarBackground], without its
/// hairline while a filter bar is pinned beneath (see [BarJoin]).
class HeaderGlass extends StatelessWidget {
  const HeaderGlass({required this.scrolledUnder, super.key});

  final bool scrolledUnder;

  @override
  Widget build(BuildContext context) {
    final join = BarJoin.of(context);
    if (join == null) return GlassBarBackground(scrolledUnder: scrolledUnder);
    return ValueListenableBuilder<bool>(
      valueListenable: join,
      builder: (context, joined, _) =>
          GlassBarBackground(scrolledUnder: scrolledUnder, hairline: !joined),
    );
  }
}
