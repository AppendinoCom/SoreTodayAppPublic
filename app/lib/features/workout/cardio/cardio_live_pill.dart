import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/cardio/segment_clock.dart';
import '../../../domain/watch/watch_live.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cardio/cardio.dart';
import '../../common/sentence_case.dart';

/// The live view's controls as a capsule floating over the pages: Pause
/// (or Resume) on the left, the session's time in the middle, Finish on
/// the right; Start alone before the session began. Paused, the time
/// dims and says so.
class CardioLivePill extends StatelessWidget {
  const CardioLivePill({
    required this.clock,
    required this.live,
    required this.now,
    required this.controls,
    required this.onFinished,
    super.key,
  });

  final SegmentClock? clock;
  final WatchLive? live;
  final DateTime now;
  final SessionControls? controls;
  final VoidCallback onFinished;

  /// The room the pill takes above the bottom safe area, for the pages to
  /// keep clear of it.
  static const double reserve = 104;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      key: const Key('live_pill'),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: _content(context),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final clock = this.clock;
    final controls = this.controls;
    final elapsed = clock != null && clock.isStarted
        ? clock.elapsed(now)
        : live?.elapsed ?? 0;
    final canRun = clock != null && controls != null && !clock.isFinished;
    final isPaused = clock?.isPaused ?? false;
    final time = _Time(
      text: liveClock(elapsed),
      label: isPaused ? l10n.watchLivePaused : l10n.cardioLiveElapsed,
      color: isPaused ? c.mu : c.ac,
      labelColor: isPaused ? c.am : c.mu,
    );
    if (!canRun) {
      return Row(
        children: [
          const _Slot(),
          Expanded(child: time),
          const _Slot(),
        ],
      );
    }
    if (!clock.isStarted) {
      return Row(
        children: [
          const _Slot(),
          Expanded(child: time),
          PillButton(
            key: const Key('live_start'),
            icon: Icons.play_arrow_rounded,
            label: l10n.cardioTimerStart,
            color: c.gr,
            onTap: controls.start,
          ),
        ],
      );
    }
    return Row(
      children: [
        PillButton(
          key: const Key('live_pause'),
          icon: isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
          label: isPaused ? l10n.watchLiveResume : l10n.watchLivePause,
          color: isPaused ? c.gr : c.am,
          onTap: isPaused ? controls.resume : controls.pause,
        ),
        Expanded(child: time),
        PillButton(
          key: const Key('live_finish'),
          icon: Icons.stop_rounded,
          label: l10n.cardioLiveFinish,
          color: c.rd,
          onTap: () {
            controls.finish();
            onFinished();
          },
        ),
      ],
    );
  }
}

/// The time in the middle of the pill, its label under it.
class _Time extends StatelessWidget {
  const _Time({
    required this.text,
    required this.label,
    required this.color,
    required this.labelColor,
  });

  final String text;
  final String label;
  final Color color;
  final Color labelColor;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: AppText.big.copyWith(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            child: Text(text, key: const Key('live_elapsed'), maxLines: 1),
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label.upperIn(context),
            maxLines: 1,
            style: AppText.eyebrow.copyWith(color: labelColor),
          ),
        ),
      ],
    ),
  );
}

/// The room of a round button where there is none, so the time stays
/// centred.
class _Slot extends StatelessWidget {
  const _Slot();

  @override
  Widget build(BuildContext context) =>
      const SizedBox(width: PillButton.size, height: PillButton.size);
}

/// A round button of the pill: a tinted disc with the icon in [color].
class PillButton extends StatelessWidget {
  const PillButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    super.key,
  });

  static const double size = 60;

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: Tooltip(
      message: label,
      child: Material(
        color: color.withValues(alpha: 0.2),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, color: color, size: 32),
          ),
        ),
      ),
    ),
  );
}
