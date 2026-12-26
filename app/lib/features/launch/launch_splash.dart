import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'launch_logic.dart';
import 'launch_mark_painter.dart';

/// Plays the launch animation once over [child], then gets out of the way.
/// A tap skips it; with reduced motion it does not play at all. The app
/// builds underneath meanwhile, so nothing waits on the animation.
class LaunchSplash extends StatefulWidget {
  const LaunchSplash({super.key, required this.child});

  final Widget child;

  @override
  State<LaunchSplash> createState() => _LaunchSplashState();
}

class _LaunchSplashState extends State<LaunchSplash>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_onTick);
  Duration _elapsed = Duration.zero;
  bool _done = false;
  bool _landed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_done || _ticker.isActive) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _done = true;
    } else {
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed) {
    if (elapsed >= LaunchTimes.total) return _finish();
    if (!_landed && elapsed >= LaunchTimes.impact) {
      _landed = true;
      HapticFeedback.lightImpact();
    }
    setState(() => _elapsed = elapsed);
  }

  void _finish() {
    _ticker.stop();
    setState(() => _done = true);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The child keeps its place in the tree, so the app keeps its state
    // when the animation leaves.
    return Stack(
      fit: StackFit.expand,
      children: [widget.child, if (!_done) _splash(context)],
    );
  }

  Widget _splash(BuildContext context) {
    final frame = launchFrameAt(_elapsed);
    final height = MediaQuery.sizeOf(context).shortestSide * 0.42;
    return GestureDetector(
      key: const Key('launch-splash'),
      behavior: HitTestBehavior.opaque,
      onTap: _finish,
      child: ExcludeSemantics(
        child: Opacity(
          opacity: frame.opacity,
          child: ColoredBox(
            color: context.c.bg,
            child: CustomPaint(
              painter: LaunchMarkPainter(
                frame: frame,
                color: context.c.ac,
                markHeight: height,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
