import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/cardio/segment_clock.dart';
import '../../l10n/generated/app_localizations.dart';
import 'cardio_segments_view.dart';

/// Start / pause / resume and next of a segment timer.
class SegmentButtons extends StatelessWidget {
  const SegmentButtons({
    required this.clock,
    required this.onStart,
    required this.onPause,
    required this.onResume,
    required this.onNext,
    this.isFinish = false,
    super.key,
  });

  final SegmentClock clock;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onNext;

  /// The second button ends the session (Finish) rather than a segment.
  final bool isFinish;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, icon, onTap) = !clock.isStarted
        ? (l10n.cardioTimerStart, Icons.play_arrow_rounded, onStart)
        : clock.isPaused
        ? (l10n.cardioTimerResume, Icons.play_arrow_rounded, onResume)
        : (l10n.cardioTimerPause, Icons.pause_rounded, onPause);
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: FilledButton.icon(
            key: const Key('cardio_timer_toggle'),
            onPressed: onTap,
            icon: Icon(icon),
            label: Text(label),
          ),
        ),
        const SizedBox(width: 10),
        // The theme's buttons are full width; both share the row.
        Expanded(
          flex: 2,
          child: OutlinedButton.icon(
            key: const Key('cardio_timer_next'),
            onPressed: clock.isStarted ? onNext : null,
            icon: Icon(isFinish ? Icons.stop_rounded : Icons.skip_next_rounded),
            label: Text(
              isFinish ? l10n.cardioTimerFinish : l10n.cardioTimerNext,
            ),
          ),
        ),
      ],
    );
  }
}

/// A strip of the segments, each as wide as its time, the done ones full.
class SegmentStrip extends StatelessWidget {
  const SegmentStrip({required this.clock, super.key});

  final SegmentClock clock;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SizedBox(
      height: 6,
      child: Row(
        children: [
          for (final (i, segment) in clock.segments.indexed)
            Expanded(
              flex: segment.estimatedSeconds().clamp(1, 1 << 20),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 1),
                decoration: BoxDecoration(
                  color: segmentColor(c, segment.kind).withValues(
                    alpha: i < clock.index
                        ? 1
                        : (i == clock.index ? 0.6 : 0.22),
                  ),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
