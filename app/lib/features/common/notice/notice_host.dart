import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'notice_bubble.dart';
import 'notice_controller.dart';
import 'notice_logic.dart';
import 'notice_swipe.dart';

/// Where the app's notices are shown: over everything below it, the pages,
/// their sheets and dialogs too. Sits in `MaterialApp.builder`, above the
/// navigator, so a notice stays when the page that raised it closes.
class NoticeHost extends StatefulWidget {
  const NoticeHost({required this.child, super.key});

  final Widget child;

  @override
  State<NoticeHost> createState() => _NoticeHostState();
}

class _NoticeHostState extends State<NoticeHost> {
  final _controller = NoticeController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _NoticeScope(
    controller: _controller,
    child: Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        NoticeLayer(controller: _controller),
      ],
    ),
  );
}

class _NoticeScope extends InheritedWidget {
  const _NoticeScope({required this.controller, required super.child});

  final NoticeController controller;

  @override
  bool updateShouldNotify(_NoticeScope oldWidget) =>
      oldWidget.controller != controller;
}

/// The way to show a notice from anywhere in the app.
abstract final class Notices {
  static final _byOverlay = Expando<NoticeController>();

  /// The notices of the app around [context]. Take it before an `await`,
  /// like a navigator. Without a [NoticeHost] (a bare test app) the
  /// notices go into the topmost overlay instead.
  static NoticeController of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<_NoticeScope>();
    if (scope != null) return scope.controller;
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return NoticeController();
    return _byOverlay[overlay] ??= _attach(overlay);
  }

  static NoticeController _attach(OverlayState overlay) {
    final controller = NoticeController();
    overlay.insert(
      OverlayEntry(
        builder: (_) => NoticeLayer(controller: controller, owned: true),
      ),
    );
    return controller;
  }
}

/// Shows the notice of [controller] at the top, under the status bar and
/// the height of a header, so the header's back and save stay reachable
/// and nothing at the bottom (the main button, the tab bar, the keyboard)
/// is ever covered. A new notice slides in over the one it replaces.
class NoticeLayer extends StatefulWidget {
  const NoticeLayer({required this.controller, this.owned = false, super.key});

  final NoticeController controller;

  /// Whether the controller goes with this layer (the overlay fallback).
  final bool owned;

  @override
  State<NoticeLayer> createState() => _NoticeLayerState();
}

class _NoticeLayerState extends State<NoticeLayer> {
  int? _shownId;

  static const _maxWidth = 520.0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    if (widget.owned) widget.controller.dispose();
    super.dispose();
  }

  void _changed() {
    final notice = widget.controller.current;
    if (notice != null && notice.id != _shownId) _announce(notice);
    _shownId = notice?.id;
    setState(() {});
  }

  void _announce(Notice notice) {
    if (noticeTaps(notice)) HapticFeedback.lightImpact();
    SemanticsService.sendAnnouncement(
      View.of(context),
      notice.text,
      Directionality.of(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller
      ..screenReader = MediaQuery.accessibleNavigationOf(context);
    final still = MediaQuery.disableAnimationsOf(context);
    final notice = controller.current;
    final safe = MediaQuery.paddingOf(context);
    return Positioned(
      top: safe.top + kToolbarHeight + 4,
      left: safe.left + 12,
      right: safe.right + 12,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: AnimatedSwitcher(
            duration: still ? Duration.zero : const Duration(milliseconds: 240),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: _transition,
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topCenter,
              children: [...previous, ?current],
            ),
            child: notice == null
                ? const SizedBox.shrink(key: ValueKey('no_notice'))
                : _bubble(controller, notice),
          ),
        ),
      ),
    );
  }

  Widget _bubble(NoticeController controller, Notice notice) {
    final stays = noticeLifetime(notice, screenReader: controller.screenReader);
    return NoticeSwipe(
      key: ValueKey(notice.id),
      onGone: () => controller.dismiss(id: notice.id),
      onHold: controller.hold,
      onRelease: controller.release,
      child: NoticeBubble(
        notice: notice,
        onAction: () => controller.act(notice.id),
        onClose: stays == null ? () => controller.dismiss(id: notice.id) : null,
      ),
    );
  }

  static Widget _transition(Widget child, Animation<double> animation) =>
      FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, -0.35),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      );
}
