import 'package:flutter/widgets.dart';

/// Room for the bars floating over a page: the header and status bar at
/// the top, the tab bar (or the home indicator) at the bottom, as the
/// enclosing scaffolds publish them through [MediaQuery].
extension BarInsets on EdgeInsets {
  /// This padding plus the bars above and below, for a scroll view whose
  /// content runs beneath them: its first and last items rest clear.
  EdgeInsets underBars(BuildContext context) {
    final bars = MediaQuery.paddingOf(context);
    return copyWith(top: top + bars.top, bottom: bottom + bars.bottom);
  }

  /// This padding plus the bar below only.
  EdgeInsets underBottomBar(BuildContext context) =>
      copyWith(bottom: bottom + MediaQuery.paddingOf(context).bottom);
}
