import 'package:flutter/widgets.dart';

/// How many sheets and other pop-ups are open on the tabs' own
/// navigators. A sheet opened in a tab lies under the shell's floating
/// bars, so the shell hides them while one is open, as a sheet pushed on
/// the root would cover them.
class ShellModals extends ValueNotifier<int> {
  ShellModals() : super(0);

  /// An observer for one tab's navigator (each navigator needs its own).
  NavigatorObserver observer() => _ModalObserver(this);

  void _opened() => value++;

  void _closed() {
    if (value > 0) value--;
  }
}

class _ModalObserver extends NavigatorObserver {
  _ModalObserver(this.modals);

  final ShellModals modals;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PopupRoute) modals._opened();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PopupRoute) modals._closed();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PopupRoute) modals._closed();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (oldRoute is PopupRoute) modals._closed();
    if (newRoute is PopupRoute) modals._opened();
  }
}
