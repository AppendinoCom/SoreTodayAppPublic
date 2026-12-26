import 'package:material_ui/material_ui.dart';

/// Lets the lifter throw a notice away: up, or to either side. A short
/// drag springs back. While it is held the notice does not go on its own.
class NoticeSwipe extends StatefulWidget {
  const NoticeSwipe({
    required this.child,
    required this.onGone,
    required this.onHold,
    required this.onRelease,
    super.key,
  });

  final Widget child;

  /// Thrown away: the notice is done with.
  final VoidCallback onGone;
  final VoidCallback onHold;

  /// Let go without throwing it away.
  final VoidCallback onRelease;

  @override
  State<NoticeSwipe> createState() => _NoticeSwipeState();
}

class _NoticeSwipeState extends State<NoticeSwipe>
    with SingleTickerProviderStateMixin {
  late final _motion = AnimationController(vsync: this)..addListener(_follow);
  Animation<Offset>? _path;
  Offset _offset = Offset.zero;

  /// The bubble's width, read when a drag starts.
  double _width = 1;

  /// How far up, or what share of the width sideways, throws it away.
  static const _upward = 24.0;
  static const _sideways = 0.3;
  static const _flick = 600.0;

  void _follow() {
    final path = _path;
    if (path != null) setState(() => _offset = path.value);
  }

  void _start(DragStartDetails _) {
    _width = context.size?.width ?? 1;
    _motion.stop();
    widget.onHold();
  }

  void _update(DragUpdateDetails details) {
    final d = details.delta;
    // Down is not a way out: it gives a little, then holds.
    final dy = _offset.dy + (_offset.dy + d.dy > 0 ? d.dy * 0.2 : d.dy);
    setState(() => _offset = Offset(_offset.dx + d.dx, dy));
  }

  void _end(DragEndDetails details) {
    final size = context.size ?? Size.zero;
    final v = details.velocity.pixelsPerSecond;
    final sideways =
        _offset.dx.abs() > size.width * _sideways ||
        (v.dx.abs() > _flick && v.dx.sign == _offset.dx.sign);
    final upward = _offset.dy < -_upward || v.dy < -_flick;
    if (sideways) {
      final side = _offset.dx.sign == 0 ? v.dx.sign : _offset.dx.sign;
      _move(Offset(side * size.width * 1.2, _offset.dy), gone: true);
      return;
    }
    if (upward) {
      _move(Offset(_offset.dx, -size.height * 2 - 120), gone: true);
      return;
    }
    _move(Offset.zero, gone: false);
  }

  Future<void> _move(Offset to, {required bool gone}) async {
    final still = MediaQuery.disableAnimationsOf(context);
    _path = Tween(
      begin: _offset,
      end: to,
    ).animate(CurvedAnimation(parent: _motion, curve: Curves.easeOutCubic));
    _motion.duration = still
        ? Duration.zero
        : Duration(milliseconds: gone ? 180 : 220);
    try {
      await _motion.forward(from: 0).orCancel;
    } on TickerCanceled {
      return;
    }
    if (!mounted) return;
    gone ? widget.onGone() : widget.onRelease();
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fade = (_offset.dx.abs() / _width).clamp(0.0, 0.6);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: _start,
      onPanUpdate: _update,
      onPanEnd: _end,
      child: Transform.translate(
        offset: _offset,
        child: Opacity(opacity: 1 - fade, child: widget.child),
      ),
    );
  }
}
