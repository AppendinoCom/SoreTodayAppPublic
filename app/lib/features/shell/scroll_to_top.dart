import 'package:flutter/widgets.dart';

/// Puts every vertical list under [root] back at its top, at once.
///
/// The tabs keep their pages alive, so a tab would otherwise open where
/// it was left; switching tabs always shows a page from its top.
/// Sideways lists (a row of cards) keep where they are.
void scrollToTop(BuildContext root) {
  void visit(Element element) {
    if (element is StatefulElement) {
      final state = element.state;
      if (state is ScrollableState &&
          axisDirectionToAxis(state.axisDirection) == Axis.vertical) {
        final position = state.position;
        if (position.hasContentDimensions &&
            position.pixels != position.minScrollExtent) {
          position.jumpTo(position.minScrollExtent);
        }
      }
    }
    element.visitChildElements(visit);
  }

  root.visitChildElements(visit);
}
