import 'package:flutter/widgets.dart';

/// How much a page can show at once in the window it has.
enum WindowShape {
  /// One column: every phone, also on its side, and iPhone Duo closed.
  narrow,

  /// Taller than wide with room for cards in two columns: iPhone Duo open
  /// and upright, a tablet upright.
  tall,

  /// Two panes side by side: iPhone Duo open on its side, a tablet.
  wide;

  static const _twoColumns = 600.0;
  static const _twoPanes = 840.0;

  /// A phone on its side is wide but too low for panes.
  static const _paneHeight = 560.0;

  static WindowShape fromSize(Size size) {
    if (size.width >= _twoPanes && size.height >= _paneHeight) return wide;
    if (size.width >= _twoColumns && size.height > size.width) return tall;
    return narrow;
  }

  static WindowShape of(BuildContext context) =>
      fromSize(MediaQuery.sizeOf(context));
}
